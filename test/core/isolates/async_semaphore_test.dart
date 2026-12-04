import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lanlens/core/isolates/async_semaphore.dart';

void main() {
  group('AsyncSemaphore', () {
    test('defaults to max 32 concurrent permits', () {
      final semaphore = AsyncSemaphore();
      expect(semaphore.maxPermits, 32);
      expect(semaphore.availablePermits, 32);
      expect(semaphore.activePermits, 0);
      expect(semaphore.pendingCount, 0);
    });

    test('never exceeds maxPermits across concurrent tasks', () async {
      final semaphore = AsyncSemaphore(maxPermits: 32);
      var currentRunning = 0;
      var peakRunning = 0;

      final results = await semaphore.runAll<int, int>(
        List<int>.generate(128, (index) => index),
        (item) async {
          currentRunning++;
          peakRunning = max(peakRunning, currentRunning);
          await Future<void>.delayed(const Duration(milliseconds: 5));
          currentRunning--;
          return item * 2;
        },
      );

      expect(results.length, 128);
      expect(results.first, 0);
      expect(results.last, 254);
      expect(peakRunning, lessThanOrEqualTo(32));
      expect(peakRunning, 32);
      expect(semaphore.availablePermits, 32);
      expect(semaphore.activePermits, 0);
      expect(semaphore.pendingCount, 0);
    });

    test('releases permit even when action throws', () async {
      final semaphore = AsyncSemaphore(maxPermits: 1);

      await expectLater(
        semaphore.withPermit<void>(() async {
          expect(semaphore.activePermits, 1);
          throw StateError('socket error');
        }),
        throwsStateError,
      );

      expect(semaphore.availablePermits, 1);
      expect(semaphore.activePermits, 0);
    });

    test('streamBatched streams results as tasks complete within bound', () async {
      final semaphore = AsyncSemaphore(maxPermits: 4);
      var currentRunning = 0;
      var peakRunning = 0;

      final items = List<int>.generate(20, (i) => i);
      final emitted = await semaphore
          .streamBatched<int, int>(items, (item) async {
            currentRunning++;
            peakRunning = max(peakRunning, currentRunning);
            await Future<void>.delayed(
              Duration(milliseconds: (item % 3) + 1),
            );
            currentRunning--;
            return item;
          })
          .toList();

      expect(emitted.length, 20);
      expect(emitted.toSet(), items.toSet());
      expect(peakRunning, lessThanOrEqualTo(4));
      expect(semaphore.availablePermits, 4);
    });
  });
}
