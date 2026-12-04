import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lanlens/core/error/exceptions.dart';
import 'package:lanlens/features/ssl_dns_inspector/domain/entities/dns_record.dart';

/// Data source that queries DNS records via DNS-over-HTTPS (DoH).
abstract interface class DnsOverHttpsDataSource {
  Future<List<DnsRecord>> lookupRecords(
    String domain, {
    List<String> recordTypes = const ['A', 'AAAA', 'CNAME', 'MX', 'NS', 'TXT'],
    DohProvider provider = DohProvider.cloudflare,
  });
}

/// DNS-over-HTTPS implementation supporting Cloudflare (`1.1.1.1`) and
/// Google (`8.8.8.8`) JSON API endpoints.
@LazySingleton(as: DnsOverHttpsDataSource)
class CloudflareDohDataSource implements DnsOverHttpsDataSource {
  CloudflareDohDataSource({required this.dio});

  static const _dohHeaders = {'Accept': 'application/dns-json'};

  // IANA DNS RRTYPE numbers returned in DoH JSON `Answer[].type`
  static const _ianaTypeA = 1;
  static const _ianaTypeNs = 2;
  static const _ianaTypeCname = 5;
  static const _ianaTypeMx = 15;
  static const _ianaTypeTxt = 16;
  static const _ianaTypeAaaa = 28;

  final Dio dio;

  @override
  Future<List<DnsRecord>> lookupRecords(
    String domain, {
    List<String> recordTypes = const ['A', 'AAAA', 'CNAME', 'MX', 'NS', 'TXT'],
    DohProvider provider = DohProvider.cloudflare,
  }) async {
    final results = await Future.wait(
      recordTypes.map((type) => _querySingleType(domain, type, provider)),
    );

    final seen = <DnsRecord>{};
    final allRecords = <DnsRecord>[];
    var nxdomainCount = 0;

    for (final res in results) {
      if (res.isNxdomain) nxdomainCount++;
      for (final record in res.records) {
        if (seen.add(record)) {
          allRecords.add(record);
        }
      }
    }

    if (allRecords.isEmpty &&
        recordTypes.isNotEmpty &&
        nxdomainCount == recordTypes.length) {
      throw DnsResolutionException(
        'Domain "$domain" does not exist (NXDOMAIN)',
        domain: domain,
        code: 'NXDOMAIN',
      );
    }

    return allRecords;
  }

  Future<({List<DnsRecord> records, bool isNxdomain})> _querySingleType(
    String domain,
    String type,
    DohProvider provider,
  ) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        provider.endpoint,
        queryParameters: {'name': domain, 'type': type},
        options: Options(headers: _dohHeaders),
      );

      final statusCode = response.statusCode ?? 0;
      if (statusCode < 200 || statusCode >= 300) {
        throw DnsResolutionException(
          '${provider.label} returned HTTP $statusCode for $domain ($type)',
          domain: domain,
          recordType: type,
          code: 'DOH_HTTP_$statusCode',
        );
      }

      final data = response.data;
      if (data == null) return (records: const <DnsRecord>[], isNxdomain: false);

      final rcode = data['Status'] as int? ?? 0;
      final answers = data['Answer'] as List<dynamic>?;
      if (answers == null) {
        return (records: const <DnsRecord>[], isNxdomain: rcode == 3);
      }

      final parsed = <DnsRecord>[];
      for (final rawAnswer in answers) {
        if (rawAnswer is! Map<String, dynamic>) continue;
        final record = parseAnswer(rawAnswer, type, domain);
        if (record != null) parsed.add(record);
      }
      return (records: parsed, isNxdomain: false);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw NetworkException(
          'DNS-over-HTTPS lookup failed for $domain ($type): ${e.message}',
          code: 'DOH_CONNECT_FAILED',
          cause: e,
        );
      }
      throw DnsResolutionException(
        'DoH query error for $domain ($type): ${e.message ?? e.type.name}',
        domain: domain,
        recordType: type,
        cause: e,
      );
    }
  }

  /// Parses a single JSON `Answer` entry using its IANA `type` code first,
  /// falling back to [requestedType] when `type` is omitted.
  static DnsRecord? parseAnswer(
    Map<String, dynamic> answer,
    String requestedType,
    String fallbackDomain,
  ) {
    final name = _stripTrailingDot(answer['name'] as String? ?? fallbackDomain);
    final ttl = (answer['TTL'] as num?)?.toInt() ?? 0;
    final data = (answer['data'] as String? ?? '').trim();
    if (data.isEmpty) return null;

    final rrTypeCode = (answer['type'] as num?)?.toInt();
    final effectiveType = switch (rrTypeCode) {
      _ianaTypeA => 'A',
      _ianaTypeAaaa => 'AAAA',
      _ianaTypeCname => 'CNAME',
      _ianaTypeMx => 'MX',
      _ianaTypeNs => 'NS',
      _ianaTypeTxt => 'TXT',
      _ => requestedType.toUpperCase(),
    };

    switch (effectiveType) {
      case 'A':
        return ARecord(name: name, ttl: ttl, ipv4: data);
      case 'AAAA':
        return AaaaRecord(name: name, ttl: ttl, ipv6: data);
      case 'CNAME':
        return CnameRecord(
          name: name,
          ttl: ttl,
          cname: _stripTrailingDot(data),
        );
      case 'MX':
        final parts = data.split(RegExp(r'\s+'));
        final priority = int.tryParse(parts.first) ?? 0;
        final exchange = _stripTrailingDot(
          parts.length > 1 ? parts.sublist(1).join(' ') : data,
        );
        return MxRecord(
          name: name,
          ttl: ttl,
          exchange: exchange,
          priority: priority,
        );
      case 'NS':
        return NsRecord(
          name: name,
          ttl: ttl,
          nameserver: _stripTrailingDot(data),
        );
      case 'TXT':
        return TxtRecord(
          name: name,
          ttl: ttl,
          text: _unquoteTxt(data),
        );
      default:
        return null;
    }
  }

  static String _stripTrailingDot(String value) {
    final trimmed = value.trim();
    return trimmed.endsWith('.')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }

  static String _unquoteTxt(String raw) {
    var s = raw.trim();
    if (s.startsWith('"') && s.endsWith('"') && s.length >= 2) {
      s = s.substring(1, s.length - 1);
    }
    return s.replaceAll('" "', '');
  }
}
