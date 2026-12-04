import 'dart:isolate';

/// Typed events emitted from a background worker isolate back to the main isolate.
sealed class IsolateWorkerEvent<T> {
  const IsolateWorkerEvent();
}

/// Emitted immediately after the worker isolate initializes its control channel.
final class IsolateReady<T> extends IsolateWorkerEvent<T> {
  const IsolateReady(this.controlPort);

  final SendPort controlPort;
}

/// Emitted whenever a worker isolate produces a streamed result item.
final class IsolateData<T> extends IsolateWorkerEvent<T> {
  const IsolateData(this.data);

  final T data;
}

/// Emitted periodically by long-running scans to report completion progress.
final class IsolateProgress<T> extends IsolateWorkerEvent<T> {
  const IsolateProgress({
    required this.completed,
    required this.total,
  });

  final int completed;
  final int total;

  double get fraction => total <= 0 ? 0.0 : (completed / total).clamp(0.0, 1.0);
}

/// Emitted when an error occurs inside the worker isolate.
final class IsolateErrorEvent<T> extends IsolateWorkerEvent<T> {
  const IsolateErrorEvent({
    required this.message,
    this.code,
    this.stackTrace,
  });

  final String message;
  final String? code;
  final String? stackTrace;
}

/// Emitted once when the worker isolate has finished all work cleanly.
final class IsolateCompleted<T> extends IsolateWorkerEvent<T> {
  const IsolateCompleted();
}

/// Control commands sent from the main isolate to a running worker isolate.
sealed class WorkerControlCommand {
  const WorkerControlCommand();
}

/// Requests cooperative cancellation of the worker isolate's active task.
final class CancelWorkerCommand extends WorkerControlCommand {
  const CancelWorkerCommand();
}
