import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:lanlens/core/error/failures.dart';
import 'package:lanlens/features/ssl_dns_inspector/domain/entities/entities.dart';
import 'package:lanlens/features/ssl_dns_inspector/domain/repositories/ssl_dns_repository.dart';

/// Shared helper to normalize domain/URL strings entered by users.
String normalizeInspectHost(String input) {
  var cleaned = input.trim().toLowerCase();
  if (cleaned.isEmpty) return '';

  // Strip scheme if user pasted a full URL (e.g. https://api.github.com/users)
  cleaned = cleaned.replaceFirst(RegExp(r'^[a-z][a-z0-9+\-.]*://'), '');
  // Strip path/query/fragment
  cleaned = cleaned.split(RegExp(r'[/?#]')).first;
  // Strip optional userinfo (user:pass@host)
  if (cleaned.contains('@')) {
    cleaned = cleaned.split('@').last;
  }
  // Strip trailing :port for hostnames or IPv4 (keep bracketed IPv6 intact)
  if (cleaned.startsWith('[')) {
    final endBracket = cleaned.indexOf(']');
    if (endBracket > 1) {
      cleaned = cleaned.substring(1, endBracket);
    }
  } else if (cleaned.contains(':')) {
    cleaned = cleaned.split(':').first;
  }
  // Remove trailing FQDN dot if supplied
  if (cleaned.endsWith('.')) {
    cleaned = cleaned.substring(0, cleaned.length - 1);
  }
  return cleaned;
}

/// Validates host & port and inspects the server's X.509 certificate.
@injectable
class InspectSslCertificateUseCase {
  const InspectSslCertificateUseCase(this._repository);

  final SslDnsRepository _repository;

  FutureEither<SslCertificateInfo> call(
    String domain, {
    int port = 443,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final raw = domain.trim();
    if (raw.isEmpty) {
      return const Left(ValidationFailure('Domain name cannot be empty'));
    }

    final cleaned = normalizeInspectHost(raw);
    if (!_isValidHost(cleaned)) {
      return Left(
        ValidationFailure('"$cleaned" is not a valid hostname or IPv4 address'),
      );
    }

    if (port < 1 || port > 65535) {
      return Left(
        ValidationFailure('Port must be between 1 and 65535, got $port'),
      );
    }

    return _repository.inspectCertificate(
      cleaned,
      port: port,
      timeout: timeout,
    );
  }

  static bool _isValidHost(String host) {
    if (host.isEmpty || host.length > 253) return false;
    final ipv4 = RegExp(
      r'^((25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)\.){3}'
      r'(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)$',
    );
    if (ipv4.hasMatch(host)) return true;

    final hostname = RegExp(
      r'^(?:[a-z0-9](?:[a-z0-9\-]{0,61}[a-z0-9])?\.)*'
      r'[a-z0-9](?:[a-z0-9\-]{0,61}[a-z0-9])?$',
    );
    return hostname.hasMatch(host);
  }
}
