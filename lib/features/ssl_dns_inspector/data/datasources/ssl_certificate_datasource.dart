import 'dart:async';
import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:lanlens/core/error/exceptions.dart';
import 'package:lanlens/features/ssl_dns_inspector/data/models/x509_certificate_mapper.dart';
import 'package:lanlens/features/ssl_dns_inspector/domain/entities/ssl_certificate_info.dart';

/// Data source that connects via TLS and reads the server's X.509 certificate.
abstract interface class SslCertificateDataSource {
  Future<SslCertificateInfo> fetchCertificate(
    String host, {
    int port = 443,
    Duration timeout = const Duration(seconds: 10),
  });
}

/// Real implementation using [SecureSocket.connect] from `dart:io`.
///
/// `onBadCertificate: (_) => true` allows reading expired or self-signed
/// certificates so users can inspect broken TLS endpoints too.
@LazySingleton(as: SslCertificateDataSource)
class SecureSocketCertificateDataSource implements SslCertificateDataSource {
  const SecureSocketCertificateDataSource();

  @override
  Future<SslCertificateInfo> fetchCertificate(
    String host, {
    int port = 443,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    SecureSocket? socket;
    try {
      socket = await SecureSocket.connect(
        host,
        port,
        onBadCertificate: (_) => true,
        timeout: timeout,
      );

      final cert = socket.peerCertificate;
      if (cert == null) {
        throw TlsCertificateException(
          'Server at $host:$port did not present an X.509 certificate',
          host: host,
          port: port,
        );
      }

      return X509CertificateMapper.fromDartIo(
        host: host,
        port: port,
        cert: cert,
      );
    } on TlsCertificateException {
      rethrow;
    } on HandshakeException catch (e) {
      throw TlsCertificateException(
        'TLS handshake failed for $host:$port — ${e.message}',
        host: host,
        port: port,
        cause: e,
      );
    } on TlsException catch (e) {
      throw TlsCertificateException(
        'TLS error for $host:$port — ${e.message}',
        host: host,
        port: port,
        cause: e,
      );
    } on SocketException catch (e) {
      throw SocketAppException(
        'Could not connect to $host:$port — ${e.message}',
        host: host,
        port: port,
        osErrorCode: e.osError?.errorCode,
        code: 'CERT_CONNECT_FAILED',
        cause: e,
      );
    } on TimeoutException catch (e) {
      throw TimeoutAppException(
        'TLS connection to $host:$port timed out after ${timeout.inSeconds}s',
        duration: timeout,
        code: 'CERT_TIMEOUT',
        cause: e,
      );
    } finally {
      socket?.destroy();
    }
  }
}
