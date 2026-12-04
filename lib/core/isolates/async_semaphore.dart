import 'dart:async';
import 'dart:collection';

/// FIFO async semaphore for bounding concurrent I/O operations such as
/// TCP/UDP socket connections inside worker isolates.
///
/// Defaults to [defaultMaxPermits] (`32`) to avoid exhausting OS file descriptor
/// limits (`EMFILE`) during subnet and port scans.
class AsyncSemaphore {
  AsyncSemaphore({this.maxPermits = defaultMaxPermits})
    : assert(maxPermits > 0, 'maxPermits must be greater than 0'),
      _availablePermits = maxPermits;

  /// Default maximum number of concurrent socket connections per worker isolate.
  static const int defaultMaxPermits = 32;

  /// Maximum number of concurrent permits allowed by this semaphore.
  final int maxPermits;

  int _availablePermits;
  final Queue<Completer<void>> _waitQueue = Queue<Completer<void>>();

  /// Number of permits currently available without waiting.
  int get availablePermits => _availablePermits;

  /// Number of permits currently acquired and active.
  int get activePermits => maxPermits - _availablePermits;

  /// Number of callers currently queued waiting for a permit.
  int get pendingCount => _waitQueue.length;

  /// Acquires a permit, suspending until one becomes available.
  Future<void> acquire() {
    if (_availablePermits > 0) {
      _availablePermits--;
      return Future<void>.value();
    }

    final completer = Completer<void>();
    _waitQueue.addLast(completer);
    return completer.future;
  }

  /// Releases a previously acquired permit and wakes the next queued waiter.
  void release() {
    while (_waitQueue.isNotEmpty) {
      final next = _waitQueue.removeFirst();
      if (!next.isCompleted) {
        next.complete();
        return;
      }
    }

    if (_availablePermits < maxPermits) {
      _availablePermits++;
    }
  }

  /// Executes [action] while holding a permit and always releases it afterwards.
  Future<T> withPermit<T>(Future<T> Function() action) async {
    await acquire();
    try {
      return await action();
    } finally {
      release();
    }
  }

  /// Executes [task] for every item in [items], bounded by [maxPermits], and
  /// returns results in the original input order.
  Future<List<R>> runAll<T, R>(
    Iterable<T> items,
    Future<R> Function(T item) task,
  ) {
    final futures = items
        .map((item) => withPermit(() => task(item)))
        .toList(growable: false);
    return Future.wait(futures);
  }

  /// Executes [task] for every item in [items], bounded by [maxPermits],
  /// yielding each result as soon as its individual task completes.
  Stream<R> streamBatched<T, R>(
    Iterable<T> items,
    Future<R> Function(T item) task, {
    bool Function()? isCancelled,
  }) {
    final itemList = items.toList(growable: false);
    if (itemList.isEmpty) {
      return const Stream.empty();
    }

    late final StreamController<R> controller;
    var cancelled = false;

    controller = StreamController<R>(
      onListen: () async {
        var remaining = itemList.length;

        void finishIfDone() {
          if (remaining == 0 && !controller.isClosed) {
            controller.close();
          }
        }

        for (final item in itemList) {
          if (cancelled || (isCancelled?.call() ?? false)) {
            remaining--;
            finishIfDone();
            continue;
          }

          unawaited(
            withPermit(() async {
              if (cancelled || (isCancelled?.call() ?? false)) {
                return;
              }
              final result = await task(item);
              if (!controller.isClosed &&
                  !cancelled &&
                  !(isCancelled?.call() ?? false)) {
                controller.add(result);
              }
            }).catchError((Object error, StackTrace stackTrace) {
              if (!controller.isClosed && !cancelled) {
                controller.addError(error, stackTrace);
              }
            }).whenComplete(() {
              remaining--;
              finishIfDone();
            }),
          );
        }
      },
      onCancel: () {
        cancelled = true;
      },
    );

    return controller.stream;
  }
}
