import 'package:lanlens/core/error/failures.dart';
import 'package:lanlens/features/ssl_dns_inspector/domain/entities/entities.dart';

/// Abstract contract for SSL certificate & DNS-over-HTTPS inspection.
///
/// Domain layer depends only on this interface — no Dio, no dart:io sockets.
abstract interface class SslDnsRepository {
  /// Connects to [host]:[port] via TLS and reads the server's X.509 certificate.
  FutureEither<SslCertificateInfo> inspectCertificate(
    String host, {
    int port = 443,
    Duration timeout = const Duration(seconds: 10),
  });

  /// Queries [domain] for the given [recordTypes] via the chosen [provider].
  FutureEither<List<DnsRecord>> lookupDnsRecords(
    String domain, {
    List<String> recordTypes = const ['A', 'AAAA', 'CNAME', 'MX', 'NS', 'TXT'],
    DohProvider provider = DohProvider.cloudflare,
  });
}
