import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:lanlens/core/error/failures.dart';
import 'package:lanlens/features/ssl_dns_inspector/domain/entities/entities.dart';
import 'package:lanlens/features/ssl_dns_inspector/domain/repositories/ssl_dns_repository.dart';
import 'package:lanlens/features/ssl_dns_inspector/domain/usecases/inspect_ssl_certificate_usecase.dart';

/// Validates domain and record types, then queries DNS records via DoH.
@injectable
class LookupDnsRecordsUseCase {
  const LookupDnsRecordsUseCase(this._repository);

  final SslDnsRepository _repository;

  static const supportedTypes = ['A', 'AAAA', 'CNAME', 'MX', 'NS', 'TXT'];

  FutureEither<List<DnsRecord>> call(
    String domain, {
    List<String> recordTypes = supportedTypes,
    DohProvider provider = DohProvider.cloudflare,
  }) async {
    final raw = domain.trim();
    if (raw.isEmpty) {
      return const Left(ValidationFailure('Domain name cannot be empty'));
    }

    final cleaned = normalizeInspectHost(raw);
    if (!_isValidDomain(cleaned)) {
      return Left(
        ValidationFailure('"$cleaned" is not a valid domain name'),
      );
    }

    final normalizedTypes = recordTypes
        .map((t) => t.trim().toUpperCase())
        .where((t) => t.isNotEmpty)
        .toSet()
        .toList(growable: false);

    if (normalizedTypes.isEmpty) {
      return const Left(
        ValidationFailure('At least one DNS record type must be selected'),
      );
    }

    final unsupported = normalizedTypes
        .where((t) => !supportedTypes.contains(t))
        .toList(growable: false);

    if (unsupported.isNotEmpty) {
      return Left(
        ValidationFailure(
          'Unsupported record type(s): ${unsupported.join(', ')}. '
          'Supported: ${supportedTypes.join(', ')}',
        ),
      );
    }

    return _repository.lookupDnsRecords(
      cleaned,
      recordTypes: normalizedTypes,
      provider: provider,
    );
  }

  static bool _isValidDomain(String domain) {
    if (domain.isEmpty || domain.length > 253) return false;
    final re = RegExp(
      r'^(?:[a-z0-9](?:[a-z0-9\-]{0,61}[a-z0-9])?\.)+'
      r'[a-z0-9][a-z0-9\-]{0,61}[a-z0-9]$',
    );
    return re.hasMatch(domain);
  }
}
