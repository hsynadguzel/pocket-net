import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:lanlens/core/error/failures.dart';
import 'package:lanlens/core/isolates/isolates.dart';

Future<void> _batchEmitWorker(WorkerIsolateContext<int, String> context) async {
  final items = List<int>.generate(context.params, (i) => i);
  var completed = 0;

  await for (final result in context.semaphore.streamBatched<int, String>(
    items,
    (item) async {
      await Future<void>.delayed(const Duration(milliseconds: 2));
      return 'host-192.168.1.$item (cap:${context.semaphore.maxPermits})';
    },
    isCancelled: () => context.isCancelled,
  )) {
    if (context.isCancelled) break;
    completed++;
    context.emitData(result);
    context.emitProgress(completed, items.length);
  }
}

Future<void> _singleResultWorker(
  WorkerIsolateContext<int, int> context,
) async {
  context.emitData(context.params * 10);
}

Future<void> _throwingWorker(WorkerIsolateContext<void, int> context) async {
  throw StateError('simulated worker failure');
}

Future<void> _emptyWorker(WorkerIsolateContext<void, int> context) async {}

Future<void> _infiniteWorker(WorkerIsolateContext<void, int> context) async {
  var tick = 0;
  while (!context.isCancelled) {
    context.emitData(tick++);
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  group('IsolateWorkerPool', () {
    late IsolateWorkerPool pool;

    setUp(() {
      pool = IsolateWorkerPool(
        maxConcurrentWorkers: 2,
        cancelGracePeriod: const Duration(milliseconds: 50),
      );
    });

    tearDown(() async {
      await pool.dispose();
    });

    test('spawns worker isolate with default 32-permit semaphore and streams events', () async {
      final events = await pool
          .runStream<int, String>(
            task: _batchEmitWorker,
            params: 10,
          )
          .toList();

      final dataEvents = events.whereType<IsolateData<String>>().toList();
      final progressEvents = events.whereType<IsolateProgress<String>>().toList();

      expect(dataEvents.length, 10);
      expect(
        dataEvents.every((e) => e.data.contains('(cap:32)')),
        isTrue,
      );
      expect(progressEvents.last.completed, 10);
      expect(progressEvents.last.total, 10);
      expect(events.last, isA<IsolateCompleted<String>>());
      expect(pool.activeWorkerCount, 0);
    });

    test('streamEither maps data to Right and worker errors to Left(IsolateFailure)', () async {
      final errorEvents = await pool
          .streamEither<void, int>(
            task: _throwingWorker,
            params: null,
          )
          .toList();

      expect(errorEvents.length, 1);
      expect(errorEvents.first, isA<Left<Failure, int>>());
      errorEvents.first.match(
        (failure) {
          expect(failure, isA<IsolateFailure>());
          expect(failure.message, contains('simulated worker failure'));
        },
        (_) => fail('Expected Left'),
      );
    });

    test('execute returns Right on single value and Left when empty', () async {
      final success = await pool.execute<int, int>(
        task: _singleResultWorker,
        params: 42,
      );
      expect(success, const Right<Failure, int>(420));

      final empty = await pool.execute<void, int>(
        task: _emptyWorker,
        params: null,
      );
      expect(empty, isA<Left<Failure, int>>());
    });

    test('cancelling stream subscription terminates worker cleanly', () async {
      final received = <int>[];
      final completer = Completer<void>();

      late StreamSubscription<IsolateWorkerEvent<int>> sub;
      sub = pool
          .runStream<void, int>(
            task: _infiniteWorker,
            params: null,
          )
          .listen((event) {
            if (event is IsolateData<int>) {
              received.add(event.data);
              if (received.length >= 2 && !completer.isCompleted) {
                completer.complete();
              }
            }
          });

      await completer.future;
      expect(pool.activeWorkerCount, 1);

      await sub.cancel();
      expect(pool.activeWorkerCount, 0);
      expect(received.length, greaterThanOrEqualTo(2));
    });
  });
}
