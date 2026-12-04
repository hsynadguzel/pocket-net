import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:lanlens/core/error/failures.dart';
import 'package:lanlens/features/ssl_dns_inspector/domain/entities/entities.dart';
import 'package:lanlens/features/ssl_dns_inspector/domain/repositories/ssl_dns_repository.dart';
import 'package:lanlens/features/ssl_dns_inspector/domain/usecases/lookup_dns_records_usecase.dart';
import 'package:mocktail/mocktail.dart';

class _MockSslDnsRepository extends Mock implements SslDnsRepository {}

void main() {
  late _MockSslDnsRepository mockRepo;
  late LookupDnsRecordsUseCase useCase;

  setUpAll(() {
    registerFallbackValue(DohProvider.cloudflare);
  });

  setUp(() {
    mockRepo = _MockSslDnsRepository();
    useCase = LookupDnsRecordsUseCase(mockRepo);
  });

  group('LookupDnsRecordsUseCase', () {
    test('rejects empty domain, invalid domain, empty or unsupported types', () async {
      final emptyDomain = await useCase('');
      expect(emptyDomain.getLeft().toNullable(), isA<ValidationFailure>());

      final singleLabel = await useCase('localhost');
      expect(singleLabel.getLeft().toNullable(), isA<ValidationFailure>());

      final emptyTypes = await useCase('example.com', recordTypes: const []);
      expect(emptyTypes.getLeft().toNullable(), isA<ValidationFailure>());

      final unsupportedType = await useCase(
        'example.com',
        recordTypes: const ['A', 'SRV'],
      );
      expect(unsupportedType.getLeft().toNullable(), isA<ValidationFailure>());

      verifyNever(
        () => mockRepo.lookupDnsRecords(
          any(),
          recordTypes: any(named: 'recordTypes'),
          provider: any(named: 'provider'),
        ),
      );
    });

    test('normalizes domain, deduplicates types, and forwards DoH provider', () async {
      const records = <DnsRecord>[
        ARecord(name: 'example.com', ttl: 300, ipv4: '93.184.216.34'),
        MxRecord(
          name: 'example.com',
          ttl: 3600,
          exchange: 'mail.example.com',
          priority: 10,
        ),
      ];

      when(
        () => mockRepo.lookupDnsRecords(
          'example.com',
          recordTypes: const ['A', 'MX'],
          provider: DohProvider.google,
        ),
      ).thenAnswer((_) async => const Right(records));

      final result = await useCase(
        'https://Example.COM/docs',
        recordTypes: const ['a', 'mx', 'A'],
        provider: DohProvider.google,
      );

      expect(result.isRight(), isTrue);
      expect(result.getRight().toNullable(), equals(records));
      verify(
        () => mockRepo.lookupDnsRecords(
          'example.com',
          recordTypes: const ['A', 'MX'],
          provider: DohProvider.google,
        ),
      ).called(1);
    });
  });
}
