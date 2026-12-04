import 'dart:ui' show Size;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lanlens/core/error/failures.dart';
import 'package:lanlens/features/lan_scanner/domain/entities/subnet_info.dart';
import 'package:lanlens/features/lan_scanner/domain/repositories/lan_scanner_repository.dart';
import 'package:lanlens/features/lan_scanner/domain/usecases/detect_local_subnet_usecase.dart';
import 'package:lanlens/features/lan_scanner/presentation/providers/lan_scanner_providers.dart';
import 'package:lanlens/main.dart';
import 'package:mocktail/mocktail.dart';

class _MockLanScannerRepository extends Mock implements LanScannerRepository {}

void main() {
  late _MockLanScannerRepository mockLanRepo;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    mockLanRepo = _MockLanScannerRepository();
    when(() => mockLanRepo.detectLocalSubnet()).thenAnswer(
      (_) async => const Right<Failure, SubnetInfo>(
        SubnetInfo(ipAddress: '192.168.1.50', wifiName: 'Test-WiFi'),
      ),
    );
  });

  testWidgets('PocketNetApp renders navigation destinations in dark mode', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          detectLocalSubnetUseCaseProvider.overrideWithValue(
            DetectLocalSubnetUseCase(mockLanRepo),
          ),
        ],
        child: const PocketNetApp(),
      ),
    );

    expect(find.text('PocketNet'), findsOneWidget);
    expect(find.text('OFFLINE-FIRST'), findsOneWidget);
    expect(find.text('REST Client'), findsWidgets);
    expect(find.text('LAN Scanner'), findsOneWidget);
    expect(find.text('SSL & DNS'), findsOneWidget);

    await tester.tap(find.text('LAN Scanner'));
    await tester.pumpAndSettle();

    expect(find.text('Scan /24 LAN'), findsOneWidget);
    expect(find.text('Wake-on-LAN'), findsOneWidget);

    await tester.tap(find.text('SSL & DNS'));
    await tester.pumpAndSettle();

    expect(find.text('SSL Certificate'), findsOneWidget);
    expect(find.text('Inspect'), findsOneWidget);
  });

  testWidgets('all 3 tabs render without overflow at 360x640 phone size', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          detectLocalSubnetUseCaseProvider.overrideWithValue(
            DetectLocalSubnetUseCase(mockLanRepo),
          ),
        ],
        child: const PocketNetApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('LAN Scanner'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('SSL & DNS'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
