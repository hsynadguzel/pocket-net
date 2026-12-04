import 'package:dio/dio.dart';

import '../../domain/entities/request_timings.dart';

/// Mutable per-request timing tracker shared between [TimingInterceptor] and
/// Dio progress callbacks so TTFB and total duration are measured accurately.
class RequestTimingTracker {
  RequestTimingTracker({
    this.dnsLookupMs,
    this.tcpHandshakeMs,
  });

  final Stopwatch stopwatch = Stopwatch();
  final int? dnsLookupMs;
  final int? tcpHandshakeMs;
  int? _ttfbMs;

  int? get ttfbMs => _ttfbMs;

  void start() {
    if (!stopwatch.isRunning) {
      stopwatch.start();
    }
  }

  void markFirstByte() {
    _ttfbMs ??= stopwatch.elapsedMilliseconds;
  }

  RequestTimings finish() {
    stopwatch.stop();
    final totalMs = stopwatch.elapsedMilliseconds;
    final ttfb = _ttfbMs?.clamp(0, totalMs);
    final downloadMs = ttfb != null ? (totalMs - ttfb).clamp(0, totalMs) : null;

    return RequestTimings(
      dnsLookupMs: dnsLookupMs,
      tcpHandshakeMs: tcpHandshakeMs,
      ttfbMs: ttfb,
      contentDownloadMs: downloadMs,
      totalMs: totalMs,
    );
  }
}

/// Dio interceptor that drives [RequestTimingTracker] and attaches
/// [RequestTimings] to `response.extra[timingsExtraKey]`.
class TimingInterceptor extends Interceptor {
  static const String trackerExtraKey = '_pocketnet_timing_tracker';
  static const String timingsExtraKey = '_pocketnet_timings';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final existing = options.extra[trackerExtraKey];
    final tracker = existing is RequestTimingTracker
        ? existing
        : RequestTimingTracker();
    options.extra[trackerExtraKey] = tracker;
    tracker.start();
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final tracker = response.requestOptions.extra[trackerExtraKey];
    if (tracker is RequestTimingTracker) {
      response.extra[timingsExtraKey] = tracker.finish();
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final tracker = err.requestOptions.extra[trackerExtraKey];
    if (tracker is RequestTimingTracker) {
      err.requestOptions.extra[timingsExtraKey] = tracker.finish();
    }
    handler.next(err);
  }

  /// Extracts [RequestTimings] attached to [response], if present.
  static RequestTimings? extractTimings(Response<dynamic> response) {
    return response.extra[timingsExtraKey] as RequestTimings?;
  }
}
