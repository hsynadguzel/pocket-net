import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:lanlens/core/error/failures.dart';
import 'package:lanlens/features/ssl_dns_inspector/domain/entities/entities.dart';
import 'package:lanlens/features/ssl_dns_inspector/domain/repositories/ssl_dns_repository.dart';
import 'package:lanlens/features/ssl_dns_inspector/domain/usecases/inspect_ssl_certificate_usecase.dart';
import 'package:mocktail/mocktail.dart';

class _MockSslDnsRepository extends Mock implements SslDnsRepository {}

void main() {
  late _MockSslDnsRepository mockRepo;
  late InspectSslCertificateUseCase useCase;

  setUpAll(() {
    registerFallbackValue(const Duration());
  });

  setUp(() {
    mockRepo = _MockSslDnsRepository();
    useCase = InspectSslCertificateUseCase(mockRepo);
  });

  group('InspectSslCertificateUseCase', () {
    test('rejects empty domain, invalid hostname, or invalid port', () async {
      final emptyResult = await useCase('   ');
      expect(emptyResult.isLeft(), isTrue);
      expect(emptyResult.getLeft().toNullable(), isA<ValidationFailure>());

      final invalidHost = await useCase('not a valid host!!');
      expect(invalidHost.isLeft(), isTrue);
      expect(invalidHost.getLeft().toNullable(), isA<ValidationFailure>());

      final badPortLow = await useCase('example.com', port: 0);
      expect(badPortLow.isLeft(), isTrue);
      expect(badPortLow.getLeft().toNullable(), isA<ValidationFailure>());

      final badPortHigh = await useCase('example.com', port: 70000);
      expect(badPortHigh.isLeft(), isTrue);
      expect(badPortHigh.getLeft().toNullable(), isA<ValidationFailure>());

      verifyNever(
        () => mockRepo.inspectCertificate(
          any(),
          port: any(named: 'port'),
          timeout: any(named: 'timeout'),
        ),
      );
    });

    test('normalizes full URLs and trailing dots before delegating', () async {
      final expected = SslCertificateInfo(
        host: 'api.github.com',
        port: 443,
        subject: 'CN=*.github.com, O=GitHub Inc, C=US',
        issuer: 'CN=Sectigo ECC Domain Validation Secure Server CA',
        validFrom: DateTime.utc(2026, 1, 1),
        validTo: DateTime.utc(2027, 1, 1),
        fingerprint: 'AA:BB:CC',
        sanList: const ['github.com', '*.github.com'],
      );

      when(
        () => mockRepo.inspectCertificate(
          'api.github.com',
          port: 8443,
          timeout: any(named: 'timeout'),
        ),
      ).thenAnswer((_) async => Right(expected));

      final result = await useCase(
        'HTTPS://api.github.com.:8443/users/octocat?tab=repos',
        port: 8443,
      );

      expect(result, Right<Failure, SslCertificateInfo>(expected));
      verify(
        () => mockRepo.inspectCertificate(
          'api.github.com',
          port: 8443,
          timeout: any(named: 'timeout'),
        ),
      ).called(1);
    });
  });

  group('SslCertificateInfo', () {
    test('computes expiry status, remaining days, and CN helpers', () {
      final now = DateTime.utc(2026, 6, 1);

      final healthy = SslCertificateInfo(
        host: 'example.com',
        subject: 'CN=example.com, O=Example Corp, C=US',
        issuer: 'CN=R10, O=Let\'s Encrypt, C=US',
        validFrom: DateTime.utc(2026, 3, 1),
        validTo: DateTime.utc(2026, 9, 1),
        fingerprint: '01:02:03',
      );
      expect(healthy.isExpiredAt(now), isFalse);
      expect(healthy.daysRemainingFrom(now), 92);
      expect(healthy.isExpiringSoon(days: 30, reference: now), isFalse);
      expect(healthy.commonName, 'example.com');
      expect(healthy.issuerCommonName, 'R10');

      final expiringSoon = healthy.copyWith(validTo: DateTime.utc(2026, 6, 15));
      expect(expiringSoon.isExpiringSoon(days: 30, reference: now), isTrue);

      final expired = healthy.copyWith(validTo: DateTime.utc(2026, 5, 20));
      expect(expired.isExpiredAt(now), isTrue);
      expect(expired.daysRemainingFrom(now), -12);
    });
  });
}
