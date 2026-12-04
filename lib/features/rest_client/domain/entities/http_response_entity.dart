import 'request_timings.dart';

/// Pure domain entity representing an HTTP/HTTPS response returned by a server.
class HttpResponseEntity {
  const HttpResponseEntity({
    required this.statusCode,
    required this.statusMessage,
    required this.headers,
    required this.rawBody,
    required this.prettyBody,
    required this.bodyBytesLength,
    required this.timings,
    required this.isJson,
  });

  final int statusCode;
  final String statusMessage;
  final Map<String, List<String>> headers;
  final String rawBody;
  final String prettyBody;
  final int bodyBytesLength;
  final RequestTimings timings;
  final bool isJson;

  bool get isSuccess => statusCode >= 200 && statusCode < 300;
  bool get isRedirect => statusCode >= 300 && statusCode < 400;
  bool get isClientError => statusCode >= 400 && statusCode < 500;
  bool get isServerError => statusCode >= 500;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HttpResponseEntity &&
        other.statusCode == statusCode &&
        other.statusMessage == statusMessage &&
        other.rawBody == rawBody &&
        other.prettyBody == prettyBody &&
        other.bodyBytesLength == bodyBytesLength &&
        other.timings == timings &&
        other.isJson == isJson;
  }

  @override
  int get hashCode => Object.hash(
    statusCode,
    statusMessage,
    rawBody,
    prettyBody,
    bodyBytesLength,
    timings,
    isJson,
  );
}
