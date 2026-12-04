/// Detailed millisecond timing breakdown for an executed HTTP/HTTPS request.
class RequestTimings {
  const RequestTimings({
    this.dnsLookupMs,
    this.tcpHandshakeMs,
    this.ttfbMs,
    this.contentDownloadMs,
    required this.totalMs,
  });

  final int? dnsLookupMs;
  final int? tcpHandshakeMs;
  final int? ttfbMs;
  final int? contentDownloadMs;
  final int totalMs;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RequestTimings &&
        other.dnsLookupMs == dnsLookupMs &&
        other.tcpHandshakeMs == tcpHandshakeMs &&
        other.ttfbMs == ttfbMs &&
        other.contentDownloadMs == contentDownloadMs &&
        other.totalMs == totalMs;
  }

  @override
  int get hashCode => Object.hash(
    dnsLookupMs,
    tcpHandshakeMs,
    ttfbMs,
    contentDownloadMs,
    totalMs,
  );
}
