import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lanlens/core/error/exceptions.dart';
import 'package:lanlens/core/error/failures.dart';
import 'package:lanlens/core/isolates/isolate_worker_pool.dart';
import 'package:lanlens/features/lan_scanner/data/datasources/mdns_resolver_service.dart';
import 'package:lanlens/features/lan_scanner/data/datasources/network_info_datasource.dart';
import 'package:lanlens/features/lan_scanner/data/datasources/wake_on_lan_datasource.dart';
import 'package:lanlens/features/lan_scanner/data/repositories/lan_scanner_repository_impl.dart';
import 'package:lanlens/features/lan_scanner/domain/entities/entities.dart';
import 'package:mocktail/mocktail.dart';

class _MockNetworkInfoDataSource extends Mock
    implements NetworkInfoDataSource {}

class _MockMdnsResolverService extends Mock implements MdnsResolverService {}

class _MockWakeOnLanDataSource extends Mock implements WakeOnLanDataSource {}

void main() {
  late _MockNetworkInfoDataSource networkInfo;
  late IsolateWorkerPool isolatePool;
  late _MockMdnsResolverService mdnsResolver;
  late _MockWakeOnLanDataSource wolDataSource;
  late LanScannerRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(const WakeOnLanRequest(macAddress: '00:00:00:00:00:00'));
    registerFallbackValue(const Duration());
  });

  setUp(() {
    networkInfo = _MockNetworkInfoDataSource();
    isolatePool = IsolateWorkerPool();
    mdnsResolver = _MockMdnsResolverService();
    wolDataSource = _MockWakeOnLanDataSource();

    when(
      () => mdnsResolver.discoverHostnames(timeout: any(named: 'timeout')),
    ).thenAnswer((_) async => const {});

    repository = LanScannerRepositoryImpl(
      networkInfo,
      isolatePool,
      mdnsResolver,
      wolDataSource,
    );
  });

  tearDown(() async {
    await isolatePool.dispose();
  });

  group('LanScannerRepositoryImpl', () {
    test('detectLocalSubnet maps NetworkException to NetworkFailure', () async {
      when(() => networkInfo.detectLocalSubnet()).thenThrow(
        const NetworkException('No Wi-Fi', code: 'NO_LOCAL_NETWORK'),
      );

      final result = await repository.detectLocalSubnet();
      expect(result.isLeft(), isTrue);
      result.match(
        (failure) => expect(failure, isA<NetworkFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('scanDevicePorts detects an open loopback TCP port inside Worker Isolate', () async {
      final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final openPort = server.port;

      try {
        var lastCompleted = 0;
        var lastTotal = 0;

        final results = await repository
            .scanDevicePorts(
              ipAddress: '127.0.0.1',
              ports: [openPort, openPort + 1],
              timeout: const Duration(milliseconds: 300),
              onProgress: (completed, total) {
                lastCompleted = completed;
                lastTotal = total;
              },
            )
            .toList();

        final openPorts = results
            .map((e) => e.getRight().toNullable())
            .whereType<OpenPortInfo>()
            .toList();

        expect(openPorts.any((p) => p.port == openPort), isTrue);
        expect(lastCompleted, 2);
        expect(lastTotal, 2);
      } finally {
        await server.close();
      }
    });

    test('sendWakeOnLan maps SocketException to SocketFailure', () async {
      when(() => wolDataSource.sendMagicPacket(any())).thenThrow(
        const SocketException('Permission denied', port: 9),
      );

      final result = await repository.sendWakeOnLan(
        const WakeOnLanRequest(macAddress: 'AA:BB:CC:DD:EE:FF'),
      );

      expect(result.isLeft(), isTrue);
      result.match(
        (failure) => expect(failure, isA<SocketFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });
}
