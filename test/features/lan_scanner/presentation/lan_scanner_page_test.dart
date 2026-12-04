import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lanlens/core/error/failures.dart';
import 'package:lanlens/core/theme/app_theme.dart';
import 'package:lanlens/features/lan_scanner/domain/entities/entities.dart';
import 'package:lanlens/features/lan_scanner/domain/repositories/lan_scanner_repository.dart';
import 'package:lanlens/features/lan_scanner/domain/usecases/detect_local_subnet_usecase.dart';
import 'package:lanlens/features/lan_scanner/domain/usecases/scan_device_ports_usecase.dart';
import 'package:lanlens/features/lan_scanner/domain/usecases/scan_lan_subnet_usecase.dart';
import 'package:lanlens/features/lan_scanner/domain/usecases/send_wake_on_lan_usecase.dart';
import 'package:lanlens/features/lan_scanner/presentation/pages/lan_scanner_page.dart';
import 'package:lanlens/features/lan_scanner/presentation/providers/lan_scanner_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockLanScannerRepository extends Mock implements LanScannerRepository {}

void main() {
  late _MockLanScannerRepository mockRepo;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    registerFallbackValue(const SubnetInfo(ipAddress: '192.168.1.10'));
    registerFallbackValue(const WakeOnLanRequest(macAddress: '00:00:00:00:00:00'));
    registerFallbackValue(const Duration());
  });

  setUp(() {
    mockRepo = _MockLanScannerRepository();
    when(() => mockRepo.detectLocalSubnet()).thenAnswer(
      (_) async => const Right<Failure, SubnetInfo>(
        SubnetInfo(
          ipAddress: '192.168.1.45',
          gatewayIp: '192.168.1.1',
          wifiName: 'PocketLab-WiFi',
        ),
      ),
    );
  });

  Widget buildSubject() {
    return ProviderScope(
      overrides: [
        detectLocalSubnetUseCaseProvider.overrideWithValue(
          DetectLocalSubnetUseCase(mockRepo),
        ),
        scanLanSubnetUseCaseProvider.overrideWithValue(
          ScanLanSubnetUseCase(mockRepo),
        ),
        scanDevicePortsUseCaseProvider.overrideWithValue(
          ScanDevicePortsUseCase(mockRepo),
        ),
        sendWakeOnLanUseCaseProvider.overrideWithValue(
          SendWakeOnLanUseCase(mockRepo),
        ),
      ],
      child: MaterialApp(
        themeMode: ThemeMode.dark,
        darkTheme: AppTheme.darkTheme,
        home: const Scaffold(body: LanScannerPage()),
      ),
    );
  }

  testWidgets('detects subnet, streams discovered devices, and sends WoL packet', (
    WidgetTester tester,
  ) async {
    when(
      () => mockRepo.scanSubnet(
        subnet: any(named: 'subnet'),
        probePorts: any(named: 'probePorts'),
        timeout: any(named: 'timeout'),
        onProgress: any(named: 'onProgress'),
      ),
    ).thenAnswer((invocation) {
      final onProgress =
          invocation.namedArguments[#onProgress]
              as void Function(int, int)?;
      onProgress?.call(254, 254);
      return Stream<Either<Failure, NetworkDevice>>.fromIterable([
        Right<Failure, NetworkDevice>(
          NetworkDevice(
            ipAddress: '192.168.1.1',
            hostname: 'gateway.local',
            latencyMs: 2,
            isGateway: true,
            openPorts: const [OpenPortInfo(port: 80, serviceName: 'HTTP')],
            discoveredAt: DateTime(2026),
          ),
        ),
        Right<Failure, NetworkDevice>(
          NetworkDevice(
            ipAddress: '192.168.1.20',
            hostname: 'nas-box.local',
            latencyMs: 4,
            openPorts: const [OpenPortInfo(port: 22, serviceName: 'SSH')],
            discoveredAt: DateTime(2026),
          ),
        ),
      ]);
    });

    when(() => mockRepo.sendWakeOnLan(any())).thenAnswer(
      (_) async => const Right<Failure, void>(null),
    );

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('PocketLab-WiFi'), findsOneWidget);
    expect(find.text('192.168.1.0/24  •  IP 192.168.1.45'), findsOneWidget);

    await tester.tap(find.text('Scan /24 LAN'));
    await tester.pumpAndSettle();

    expect(find.text('192.168.1.1'), findsOneWidget);
    expect(find.text('gateway.local'), findsOneWidget);
    expect(find.text('192.168.1.20'), findsOneWidget);
    expect(find.text('2 online'), findsOneWidget);

    await tester.tap(find.text('Wake-on-LAN'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ).first,
      'AA:BB:CC:DD:EE:FF',
    );
    await tester.tap(find.text('Send Magic Packet'));
    await tester.pumpAndSettle();

    verify(() => mockRepo.sendWakeOnLan(any())).called(1);
  });
}
