import 'dart:io';

import 'package:injectable/injectable.dart';

/// Measured pre-flight DNS resolution and TCP handshake latencies in ms.
class ConnectionTimingResult {
  const ConnectionTimingResult({
    this.dnsLookupMs,
    this.tcpHandshakeMs,
  });

  final int? dnsLookupMs;
  final int? tcpHandshakeMs;
}

/// Probes DNS lookup and TCP socket handshake latency for an HTTP(S) target.
abstract interface class NetworkTimingProbe {
  Future<ConnectionTimingResult> probe(
    Uri uri, {
    Duration timeout = const Duration(seconds: 3),
  });
}

/// Default `dart:io` implementation of [NetworkTimingProbe].
@LazySingleton(as: NetworkTimingProbe)
class SocketNetworkTimingProbe implements NetworkTimingProbe {
  const SocketNetworkTimingProbe();

  @override
  Future<ConnectionTimingResult> probe(
    Uri uri, {
    Duration timeout = const Duration(seconds: 3),
  }) async {
    final host = uri.host;
    if (host.isEmpty) {
      return const ConnectionTimingResult();
    }

    final port = uri.hasPort
        ? uri.port
        : (uri.scheme == 'https' ? 443 : 80);

    int? dnsMs;
    int? tcpMs;
    InternetAddress? targetAddress = InternetAddress.tryParse(host);

    try {
      if (targetAddress == null) {
        final dnsSw = Stopwatch()..start();
        final addresses = await InternetAddress.lookup(host).timeout(timeout);
        dnsSw.stop();
        dnsMs = dnsSw.elapsedMilliseconds;
        if (addresses.isNotEmpty) {
          targetAddress = addresses.first;
        }
      } else {
        dnsMs = 0;
      }

      if (targetAddress != null) {
        final tcpSw = Stopwatch()..start();
        final socket = await Socket.connect(
          targetAddress,
          port,
          timeout: timeout,
        );
        tcpSw.stop();
        tcpMs = tcpSw.elapsedMilliseconds;
        socket.destroy();
      }
    } catch (_) {
      // Pre-probe is best-effort diagnostics; let Dio report authoritative errors.
    }

    return ConnectionTimingResult(
      dnsLookupMs: dnsMs,
      tcpHandshakeMs: tcpMs,
    );
  }
}
