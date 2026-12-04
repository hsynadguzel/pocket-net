import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lanlens/core/error/exceptions.dart';
import 'package:lanlens/core/error/failures.dart';
import 'package:lanlens/features/ssl_dns_inspector/data/datasources/dns_over_https_datasource.dart';
import 'package:lanlens/features/ssl_dns_inspector/data/datasources/ssl_certificate_datasource.dart';
import 'package:lanlens/features/ssl_dns_inspector/data/models/x509_certificate_mapper.dart';
import 'package:lanlens/features/ssl_dns_inspector/data/repositories/ssl_dns_repository_impl.dart';
import 'package:lanlens/features/ssl_dns_inspector/domain/entities/entities.dart';
import 'package:mocktail/mocktail.dart';

class _MockCertDataSource extends Mock implements SslCertificateDataSource {}

class _MockDohDataSource extends Mock implements DnsOverHttpsDataSource {}

class _MockDio extends Mock implements Dio {}

void main() {
  setUpAll(() {
    registerFallbackValue(DohProvider.cloudflare);
    registerFallbackValue(const Duration());
    registerFallbackValue(Options());
  });

  group('X509CertificateMapper', () {
    test('computes standard FIPS 180-4 SHA-256 digest', () {
      final digest = X509CertificateMapper.computeSha256(utf8.encode('abc'));
      final hex = digest
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join();
      expect(
        hex,
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
    });

    test('extracts dNSName and IPv4 SAN entries from DER extension bytes', () {
      // Minimal DER snippet:
      // OID 2.5.29.17 (06 03 55 1D 11) +
      // OCTET STRING (04 1A) -> SEQUENCE (30 18) ->
      //   dNSName "api.test.io" (82 0B ...)
      //   iPAddress 1.1.1.1    (87 04 01 01 01 01)
      final dnsBytes = utf8.encode('api.test.io');
      final seqPayload = <int>[
        0x82, dnsBytes.length, ...dnsBytes,
        0x87, 0x04, 1, 1, 1, 1,
      ];
      final der = Uint8List.fromList([
        0x30, 0x24, // dummy outer prefix
        0x06, 0x03, 0x55, 0x1D, 0x11,
        0x04, seqPayload.length + 2,
        0x30, seqPayload.length,
        ...seqPayload,
      ]);

      final sans = X509CertificateMapper.extractSubjectAltNames(der);
      expect(sans, equals(['api.test.io', '1.1.1.1']));
    });
  });

  group('CloudflareDohDataSource', () {
    late _MockDio mockDio;
    late CloudflareDohDataSource dataSource;

    setUp(() {
      mockDio = _MockDio();
      dataSource = CloudflareDohDataSource(dio: mockDio);
    });

    test('queries Google DoH, distinguishes CNAME inside A query, and deduplicates', () async {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          'https://dns.google/resolve',
          queryParameters: {'name': 'www.example.com', 'type': 'A'},
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: 'https://dns.google/resolve'),
          statusCode: 200,
          data: {
            'Status': 0,
            'Answer': [
              {
                'name': 'www.example.com.',
                'type': 5,
                'TTL': 300,
                'data': 'edge.example.com.',
              },
              {
                'name': 'edge.example.com.',
                'type': 1,
                'TTL': 120,
                'data': '93.184.216.34',
              },
            ],
          },
        ),
      );

      when(
        () => mockDio.get<Map<String, dynamic>>(
          'https://dns.google/resolve',
          queryParameters: {'name': 'www.example.com', 'type': 'MX'},
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: 'https://dns.google/resolve'),
          statusCode: 200,
          data: {
            'Status': 0,
            'Answer': [
              {
                'name': 'www.example.com.',
                'type': 15,
                'TTL': 600,
                'data': '10 mail.example.com.',
              },
            ],
          },
        ),
      );

      final records = await dataSource.lookupRecords(
        'www.example.com',
        recordTypes: const ['A', 'MX'],
        provider: DohProvider.google,
      );

      expect(records, hasLength(3));
      expect(
        records,
        containsAll([
          const CnameRecord(
            name: 'www.example.com',
            ttl: 300,
            cname: 'edge.example.com',
          ),
          const ARecord(
            name: 'edge.example.com',
            ttl: 120,
            ipv4: '93.184.216.34',
          ),
          const MxRecord(
            name: 'www.example.com',
            ttl: 600,
            exchange: 'mail.example.com',
            priority: 10,
          ),
        ]),
      );
    });

    test('throws DnsResolutionException when all queries return NXDOMAIN (Status 3)', () async {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          'https://cloudflare-dns.com/dns-query',
          queryParameters: any(named: 'queryParameters'),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(
            path: 'https://cloudflare-dns.com/dns-query',
          ),
          statusCode: 200,
          data: {'Status': 3},
        ),
      );

      await expectLater(
        () => dataSource.lookupRecords(
          'nonexistent.invalid',
          recordTypes: const ['A', 'AAAA'],
        ),
        throwsA(isA<DnsResolutionException>()),
      );
    });
  });

  group('SslDnsRepositoryImpl', () {
    late _MockCertDataSource certDataSource;
    late _MockDohDataSource dohDataSource;
    late SslDnsRepositoryImpl repository;

    setUp(() {
      certDataSource = _MockCertDataSource();
      dohDataSource = _MockDohDataSource();
      repository = SslDnsRepositoryImpl(certDataSource, dohDataSource);
    });

    test('maps TLS and socket exceptions to Failures', () async {
      when(
        () => certDataSource.fetchCertificate(
          any(),
          port: any(named: 'port'),
          timeout: any(named: 'timeout'),
        ),
      ).thenThrow(
        const TlsCertificateException('Handshake failed', host: 'bad.test'),
      );

      final tlsResult = await repository.inspectCertificate('bad.test');
      expect(tlsResult.getLeft().toNullable(), isA<TlsCertificateFailure>());

      when(
        () => dohDataSource.lookupRecords(
          any(),
          recordTypes: any(named: 'recordTypes'),
          provider: any(named: 'provider'),
        ),
      ).thenThrow(const SocketException('Network unreachable'));

      final dnsResult = await repository.lookupDnsRecords('example.com');
      expect(dnsResult.getLeft().toNullable(), isA<SocketFailure>());
    });
  });
}
