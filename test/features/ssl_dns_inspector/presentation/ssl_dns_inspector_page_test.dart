import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lanlens/core/error/failures.dart';
import 'package:lanlens/core/theme/app_theme.dart';
import 'package:lanlens/features/ssl_dns_inspector/domain/entities/entities.dart';
import 'package:lanlens/features/ssl_dns_inspector/domain/repositories/ssl_dns_repository.dart';
import 'package:lanlens/features/ssl_dns_inspector/domain/usecases/inspect_ssl_certificate_usecase.dart';
import 'package:lanlens/features/ssl_dns_inspector/domain/usecases/lookup_dns_records_usecase.dart';
import 'package:lanlens/features/ssl_dns_inspector/presentation/pages/ssl_dns_inspector_page.dart';
import 'package:lanlens/features/ssl_dns_inspector/presentation/providers/ssl_dns_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockSslDnsRepository extends Mock implements SslDnsRepository {}

void main() {
  late _MockSslDnsRepository mockRepo;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    registerFallbackValue(const Duration());
    registerFallbackValue(DohProvider.cloudflare);
  });

  setUp(() {
    mockRepo = _MockSslDnsRepository();
  });

  Widget buildSubject() {
    return ProviderScope(
      overrides: [
        inspectSslCertificateUseCaseProvider.overrideWithValue(
          InspectSslCertificateUseCase(mockRepo),
        ),
        lookupDnsRecordsUseCaseProvider.overrideWithValue(
          LookupDnsRecordsUseCase(mockRepo),
        ),
      ],
      child: MaterialApp(
        themeMode: ThemeMode.dark,
        darkTheme: AppTheme.darkTheme,
        home: const Scaffold(body: SslDnsInspectorPage()),
      ),
    );
  }

  testWidgets('inspects SSL certificate and displays DoH DNS records', (
    WidgetTester tester,
  ) async {
    final futureExpiry = DateTime.now().toUtc().add(const Duration(days: 90));
    final pastIssued = DateTime.now().toUtc().subtract(
      const Duration(days: 90),
    );

    when(
      () => mockRepo.inspectCertificate(
        'api.github.com',
        port: 443,
        timeout: any(named: 'timeout'),
      ),
    ).thenAnswer(
      (_) async => Right<Failure, SslCertificateInfo>(
        SslCertificateInfo(
          host: 'api.github.com',
          port: 443,
          subject: 'CN=*.github.com, O=GitHub Inc, C=US',
          issuer: 'CN=Sectigo ECC Domain Validation CA, O=Sectigo, C=GB',
          validFrom: pastIssued,
          validTo: futureExpiry,
          fingerprint: 'DE:AD:BE:EF',
          sanList: const ['github.com', '*.github.com'],
        ),
      ),
    );

    when(
      () => mockRepo.lookupDnsRecords(
        'api.github.com',
        recordTypes: any(named: 'recordTypes'),
        provider: DohProvider.cloudflare,
      ),
    ).thenAnswer(
      (_) async => const Right<Failure, List<DnsRecord>>([
        ARecord(name: 'api.github.com', ttl: 60, ipv4: '140.82.121.6'),
        TxtRecord(
          name: 'api.github.com',
          ttl: 3600,
          text: 'v=spf1 -all',
        ),
      ]),
    );

    await tester.pumpWidget(buildSubject());

    await tester.enterText(
      find.byType(TextField).first,
      'https://api.github.com/users',
    );
    await tester.tap(find.text('Inspect'));
    await tester.pumpAndSettle();

    expect(find.text('*.github.com'), findsWidgets);
    expect(find.text('DE:AD:BE:EF'), findsOneWidget);
    expect(find.text('SUBJECT ALTERNATIVE NAMES (2)'), findsOneWidget);

    await tester.tap(find.text('DNS (2)'));
    await tester.pumpAndSettle();

    expect(find.text('140.82.121.6'), findsOneWidget);
    expect(find.text('v=spf1 -all'), findsOneWidget);
  });

  testWidgets('renders failure cards when inspection fails', (
    WidgetTester tester,
  ) async {
    when(
      () => mockRepo.inspectCertificate(
        'broken.example',
        port: 443,
        timeout: any(named: 'timeout'),
      ),
    ).thenAnswer(
      (_) async => const Left<Failure, SslCertificateInfo>(
        TlsCertificateFailure('TLS handshake failed for broken.example:443'),
      ),
    );

    when(
      () => mockRepo.lookupDnsRecords(
        'broken.example',
        recordTypes: any(named: 'recordTypes'),
        provider: DohProvider.cloudflare,
      ),
    ).thenAnswer(
      (_) async => const Left<Failure, List<DnsRecord>>(
        DnsResolutionFailure('Domain "broken.example" does not exist (NXDOMAIN)'),
      ),
    );

    await tester.pumpWidget(buildSubject());

    await tester.enterText(find.byType(TextField).first, 'broken.example');
    await tester.tap(find.text('Inspect'));
    await tester.pumpAndSettle();

    expect(
      find.text('TLS handshake failed for broken.example:443'),
      findsOneWidget,
    );

    await tester.tap(find.text('DNS (0)'));
    await tester.pumpAndSettle();

    expect(
      find.text('Domain "broken.example" does not exist (NXDOMAIN)'),
      findsOneWidget,
    );
  });

  testWidgets('renders cleanly without overflow on narrow phone viewports', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(360, 420);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final now = DateTime.now().toUtc();
    when(
      () => mockRepo.inspectCertificate(
        'example.com',
        port: 443,
        timeout: any(named: 'timeout'),
      ),
    ).thenAnswer(
      (_) async => Right<Failure, SslCertificateInfo>(
        SslCertificateInfo(
          host: 'example.com',
          port: 443,
          subject: 'CN=example.com, O=Example Organization, C=US',
          issuer: 'CN=Let\'s Encrypt R10, O=Let\'s Encrypt, C=US',
          validFrom: now.subtract(const Duration(days: 30)),
          validTo: now.add(const Duration(days: 60)),
          fingerprint: 'AA:BB:CC:DD:EE:FF',
          sanList: const ['example.com', 'www.example.com'],
        ),
      ),
    );
    when(
      () => mockRepo.lookupDnsRecords(
        'example.com',
        recordTypes: any(named: 'recordTypes'),
        provider: DohProvider.cloudflare,
      ),
    ).thenAnswer(
      (_) async => const Right<Failure, List<DnsRecord>>([
        ARecord(name: 'example.com', ttl: 300, ipv4: '93.184.216.34'),
      ]),
    );

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'example.com');
    await tester.tap(find.text('Inspect'));
    await tester.pumpAndSettle();

    expect(find.text('example.com'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
