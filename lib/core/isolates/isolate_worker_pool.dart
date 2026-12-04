import 'dart:async';
import 'dart:isolate';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../error/failures.dart';
import 'async_semaphore.dart';
import 'isolate_worker_protocol.dart';

/// Top-level or static entry function executed inside a spawned worker isolate.
typedef IsolateWorkerTask<P, R> =
    Future<void> Function(WorkerIsolateContext<P, R> context);

/// Execution context available inside a spawned worker isolate.
///
/// Provides access to the input [params], a bounded [semaphore] (defaulting to
/// 32 concurrent permits for socket I/O), cooperative cancellation state, and
/// typed emission helpers back to the main isolate.
class WorkerIsolateContext<P, R> {
  WorkerIsolateContext({
    required this.params,
    required this.semaphore,
    required this.replyPort,
  });

  final P params;
  final AsyncSemaphore semaphore;
  final SendPort replyPort;

  bool _isCancelled = false;

  /// Whether the main isolate has requested cancellation for this worker.
  bool get isCancelled => _isCancelled;

  void _markCancelled() {
    _isCancelled = true;
  }

  /// Streams a single result item back to the main isolate.
  void emitData(R data) {
    if (!_isCancelled) {
      replyPort.send(IsolateData<R>(data));
    }
  }

  /// Reports scan/task progress back to the main isolate.
  void emitProgress(int completed, int total) {
    if (!_isCancelled) {
      replyPort.send(IsolateProgress<R>(completed: completed, total: total));
    }
  }

  /// Reports an error back to the main isolate without crashing the isolate.
  void emitError(String message, {String? code, StackTrace? stackTrace}) {
    replyPort.send(
      IsolateErrorEvent<R>(
        message: message,
        code: code,
        stackTrace: stackTrace?.toString(),
      ),
    );
  }
}

class _WorkerBootstrapPayload<P, R> {
  const _WorkerBootstrapPayload({
    required this.replyPort,
    required this.params,
    required this.maxSocketConcurrency,
    required this.task,
  });

  final SendPort replyPort;
  final P params;
  final int maxSocketConcurrency;
  final IsolateWorkerTask<P, R> task;
}

Future<void> _workerBootstrap<P, R>(
  _WorkerBootstrapPayload<P, R> payload,
) async {
  final controlPort = ReceivePort();
  final context = WorkerIsolateContext<P, R>(
    params: payload.params,
    semaphore: AsyncSemaphore(maxPermits: payload.maxSocketConcurrency),
    replyPort: payload.replyPort,
  );

  final controlSub = controlPort.listen((message) {
    if (message is CancelWorkerCommand) {
      context._markCancelled();
    }
  });

  payload.replyPort.send(IsolateReady<R>(controlPort.sendPort));

  try {
    await payload.task(context);
    if (!context.isCancelled) {
      payload.replyPort.send(IsolateCompleted<R>());
    }
  } catch (error, stackTrace) {
    payload.replyPort.send(
      IsolateErrorEvent<R>(
        message: error.toString(),
        stackTrace: stackTrace.toString(),
      ),
    );
  } finally {
    await controlSub.cancel();
    controlPort.close();
  }
}

/// Manages spawning, concurrency bounding, streaming communication, and clean
/// teardown of background worker isolates for CPU- and socket-heavy tasks.
@lazySingleton
class IsolateWorkerPool {
  IsolateWorkerPool({
    this.maxConcurrentWorkers = defaultMaxConcurrentWorkers,
    this.defaultMaxSocketConcurrency = AsyncSemaphore.defaultMaxPermits,
    this.cancelGracePeriod = const Duration(milliseconds: 250),
  }) : assert(maxConcurrentWorkers > 0),
       assert(defaultMaxSocketConcurrency > 0),
       _workerGate = AsyncSemaphore(maxPermits: maxConcurrentWorkers);

  /// Default constructor used by dependency injection (`get_it` / `injectable`).
  @factoryMethod
  factory IsolateWorkerPool.standard() => IsolateWorkerPool();

  static const int defaultMaxConcurrentWorkers = 4;

  final int maxConcurrentWorkers;
  final int defaultMaxSocketConcurrency;
  final Duration cancelGracePeriod;

  final AsyncSemaphore _workerGate;
  final Set<Isolate> _activeIsolates = <Isolate>{};
  bool _isDisposed = false;

  /// Number of worker isolates currently alive in the pool.
  int get activeWorkerCount => _activeIsolates.length;

  /// Whether [dispose] has been called on this pool.
  bool get isDisposed => _isDisposed;

  /// Spawns a worker isolate for [task] and streams all [IsolateWorkerEvent]
  /// messages (ready, data, progress, error, completed) back to the caller.
  ///
  /// Cancelling the returned stream subscription sends a cooperative
  /// [CancelWorkerCommand] and kills the isolate after [cancelGracePeriod] if
  /// it has not already exited.
  Stream<IsolateWorkerEvent<R>> runStream<P, R>({
    required IsolateWorkerTask<P, R> task,
    required P params,
    int? maxSocketConcurrency,
    String? debugName,
  }) {
    if (_isDisposed) {
      return Stream<IsolateWorkerEvent<R>>.value(
        const IsolateErrorEvent(
          message: 'IsolateWorkerPool has been disposed',
          code: 'POOL_DISPOSED',
        ),
      );
    }

    final socketConcurrency =
        maxSocketConcurrency ?? defaultMaxSocketConcurrency;
    assert(socketConcurrency > 0);

    late final StreamController<IsolateWorkerEvent<R>> controller;
    ReceivePort? messagePort;
    ReceivePort? errorPort;
    ReceivePort? exitPort;
    Isolate? isolate;
    SendPort? controlPort;
    var cancelled = false;
    var cleanedUp = false;
    var permitAcquired = false;

    Future<void> cleanup({bool killIsolate = false}) async {
      if (cleanedUp) return;
      cleanedUp = true;

      if (killIsolate && isolate != null) {
        controlPort?.send(const CancelWorkerCommand());
        final target = isolate!;
        await Future<void>.delayed(cancelGracePeriod);
        if (_activeIsolates.contains(target)) {
          target.kill(priority: Isolate.immediate);
        }
      }

      if (isolate != null) {
        _activeIsolates.remove(isolate);
      }

      messagePort?.close();
      errorPort?.close();
      exitPort?.close();

      if (permitAcquired) {
        permitAcquired = false;
        _workerGate.release();
      }

      if (!controller.isClosed) {
        await controller.close();
      }
    }

    controller = StreamController<IsolateWorkerEvent<R>>(
      onListen: () async {
        try {
          await _workerGate.acquire();
          permitAcquired = true;

          if (cancelled || _isDisposed) {
            await cleanup();
            return;
          }

          messagePort = ReceivePort();
          errorPort = ReceivePort();
          exitPort = ReceivePort();

          messagePort!.listen((dynamic event) {
            if (event is IsolateReady<R>) {
              controlPort = event.controlPort;
              if (cancelled) {
                controlPort?.send(const CancelWorkerCommand());
              }
              return;
            }

            if (event is IsolateWorkerEvent<R>) {
              if (!controller.isClosed && !cancelled) {
                controller.add(event);
              }
              if (event is IsolateCompleted<R> ||
                  event is IsolateErrorEvent<R>) {
                unawaited(cleanup());
              }
            }
          });

          errorPort!.listen((dynamic errorPayload) {
            final message = errorPayload is List && errorPayload.isNotEmpty
                ? errorPayload.first.toString()
                : errorPayload.toString();
            final stack = errorPayload is List && errorPayload.length > 1
                ? errorPayload[1]?.toString()
                : null;

            if (!controller.isClosed && !cancelled) {
              controller.add(
                IsolateErrorEvent<R>(
                  message: message,
                  code: 'ISOLATE_UNCAUGHT_ERROR',
                  stackTrace: stack,
                ),
              );
            }
            unawaited(cleanup(killIsolate: true));
          });

          exitPort!.listen((_) {
            unawaited(cleanup());
          });

          isolate = await Isolate.spawn<_WorkerBootstrapPayload<P, R>>(
            _workerBootstrap<P, R>,
            _WorkerBootstrapPayload<P, R>(
              replyPort: messagePort!.sendPort,
              params: params,
              maxSocketConcurrency: socketConcurrency,
              task: task,
            ),
            onError: errorPort!.sendPort,
            onExit: exitPort!.sendPort,
            errorsAreFatal: true,
            debugName: debugName ?? 'PocketNetWorker',
          );

          _activeIsolates.add(isolate!);

          if (cancelled || _isDisposed) {
            await cleanup(killIsolate: true);
          }
        } catch (error, stackTrace) {
          if (!controller.isClosed && !cancelled) {
            controller.add(
              IsolateErrorEvent<R>(
                message: error.toString(),
                code: 'ISOLATE_SPAWN_FAILED',
                stackTrace: stackTrace.toString(),
              ),
            );
          }
          await cleanup();
        }
      },
      onCancel: () async {
        cancelled = true;
        await cleanup(killIsolate: true);
      },
    );

    return controller.stream;
  }

  /// Convenience wrapper around [runStream] that maps emitted data items and
  /// isolate errors into `Stream<Either<Failure, R>>` for domain repositories.
  StreamEither<R> streamEither<P, R>({
    required IsolateWorkerTask<P, R> task,
    required P params,
    int? maxSocketConcurrency,
    String? debugName,
  }) {
    return runStream<P, R>(
      task: task,
      params: params,
      maxSocketConcurrency: maxSocketConcurrency,
      debugName: debugName,
    ).transform(
      StreamTransformer<IsolateWorkerEvent<R>, Either<Failure, R>>.fromHandlers(
        handleData: (event, sink) {
          switch (event) {
            case IsolateData<R>(:final data):
              sink.add(Right<Failure, R>(data));
            case IsolateErrorEvent<R>(:final message, :final code):
              sink.add(
                Left<Failure, R>(IsolateFailure(message, code: code)),
              );
            case IsolateReady<R>():
            case IsolateProgress<R>():
            case IsolateCompleted<R>():
              break;
          }
        },
      ),
    );
  }

  /// Executes a single-result worker isolate task and returns the first emitted
  /// item or an [IsolateFailure] if the worker exits without producing a value.
  FutureEither<R> execute<P, R>({
    required IsolateWorkerTask<P, R> task,
    required P params,
    int? maxSocketConcurrency,
    String? debugName,
  }) async {
    R? result;
    var hasResult = false;

    await for (final event in runStream<P, R>(
      task: task,
      params: params,
      maxSocketConcurrency: maxSocketConcurrency,
      debugName: debugName,
    )) {
      switch (event) {
        case IsolateData<R>(:final data):
          result = data;
          hasResult = true;
        case IsolateErrorEvent<R>(:final message, :final code):
          return Left<Failure, R>(IsolateFailure(message, code: code));
        case IsolateReady<R>():
        case IsolateProgress<R>():
        case IsolateCompleted<R>():
          break;
      }
    }

    if (hasResult) {
      return Right<Failure, R>(result as R);
    }

    return Left<Failure, R>(
      const IsolateFailure(
        'Worker isolate completed without emitting a result',
        code: 'EMPTY_ISOLATE_RESULT',
      ),
    );
  }

  /// Kills all active isolates and marks the pool as disposed.
  @disposeMethod
  Future<void> dispose() async {
    if (_isDisposed) return;
    _isDisposed = true;
    for (final isolate in _activeIsolates.toList(growable: false)) {
      isolate.kill(priority: Isolate.immediate);
    }
    _activeIsolates.clear();
  }
}
