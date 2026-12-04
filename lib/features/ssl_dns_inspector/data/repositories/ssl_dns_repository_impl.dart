import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:lanlens/core/error/failure_mapper.dart';
import 'package:lanlens/core/error/failures.dart';
import 'package:lanlens/features/ssl_dns_inspector/data/datasources/dns_over_https_datasource.dart';
import 'package:lanlens/features/ssl_dns_inspector/data/datasources/ssl_certificate_datasource.dart';
import 'package:lanlens/features/ssl_dns_inspector/domain/entities/entities.dart';
import 'package:lanlens/features/ssl_dns_inspector/domain/repositories/ssl_dns_repository.dart';

@LazySingleton(as: SslDnsRepository)
class SslDnsRepositoryImpl implements SslDnsRepository {
  const SslDnsRepositoryImpl(
    this._certDataSource,
    this._dohDataSource,
  );

  final SslCertificateDataSource _certDataSource;
  final DnsOverHttpsDataSource _dohDataSource;

  @override
  FutureEither<SslCertificateInfo> inspectCertificate(
    String host, {
    int port = 443,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    try {
      final info = await _certDataSource.fetchCertificate(
        host,
        port: port,
        timeout: timeout,
      );
      return Right(info);
    } catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  FutureEither<List<DnsRecord>> lookupDnsRecords(
    String domain, {
    List<String> recordTypes = const ['A', 'AAAA', 'CNAME', 'MX', 'NS', 'TXT'],
    DohProvider provider = DohProvider.cloudflare,
  }) async {
    try {
      final records = await _dohDataSource.lookupRecords(
        domain,
        recordTypes: recordTypes,
        provider: provider,
      );
      return Right(records);
    } catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
