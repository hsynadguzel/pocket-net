import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:lanlens/core/error/failures.dart';
import 'package:lanlens/features/lan_scanner/domain/entities/open_port_info.dart';
import 'package:lanlens/features/lan_scanner/domain/repositories/lan_scanner_repository.dart';
import 'package:lanlens/features/lan_scanner/domain/usecases/scan_device_ports_usecase.dart';
import 'package:mocktail/mocktail.dart';

class _MockLanScannerRepository extends Mock implements LanScannerRepository {}

void main() {
  late _MockLanScannerRepository mockRepo;
  late ScanDevicePortsUseCase useCase;

  setUpAll(() {
    registerFallbackValue(const Duration());
  });

  setUp(() {
    mockRepo = _MockLanScannerRepository();
    useCase = ScanDevicePortsUseCase(mockRepo);
  });

  group('ScanDevicePortsUseCase', () {
    test('parsePortExpression parses lists and ranges accurately', () {
      final parsed = ScanDevicePortsUseCase.parsePortExpression(
        '443, 22, 8000-8002, 80',
      );
      expect(
        parsed.isRight(),
        isTrue,
        reason: 'Expected Right but got $parsed',
      );
      expect(
        parsed.getRight().toNullable(),
        equals([22, 80, 443, 8000, 8001, 8002]),
      );

      expect(
        ScanDevicePortsUseCase.parsePortExpression('99999').isLeft(),
        isTrue,
      );
      expect(
        ScanDevicePortsUseCase.parsePortExpression('500-100').isLeft(),
        isTrue,
      );
    });

    test('rejects invalid IPv4 addresses before calling repository', () async {
      final events = await useCase(
        ipAddress: 'not-an-ip',
        ports: const [80, 443],
      ).toList();

      expect(events.length, 1);
      expect(events.first, isA<Left<Failure, OpenPortInfo>>());
      verifyNever(
        () => mockRepo.scanDevicePorts(
          ipAddress: any(named: 'ipAddress'),
          ports: any(named: 'ports'),
          timeout: any(named: 'timeout'),
          onProgress: any(named: 'onProgress'),
        ),
      );
    });
  });
}
