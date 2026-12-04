import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:lanlens/core/error/failures.dart';
import 'package:lanlens/features/lan_scanner/data/datasources/wake_on_lan_datasource.dart';
import 'package:lanlens/features/lan_scanner/domain/entities/wake_on_lan_request.dart';
import 'package:lanlens/features/lan_scanner/domain/repositories/lan_scanner_repository.dart';
import 'package:lanlens/features/lan_scanner/domain/usecases/send_wake_on_lan_usecase.dart';
import 'package:mocktail/mocktail.dart';

class _MockLanScannerRepository extends Mock implements LanScannerRepository {}

void main() {
  late _MockLanScannerRepository mockRepo;
  late SendWakeOnLanUseCase useCase;

  setUpAll(() {
    registerFallbackValue(const WakeOnLanRequest(macAddress: '00:00:00:00:00:00'));
  });

  setUp(() {
    mockRepo = _MockLanScannerRepository();
    useCase = SendWakeOnLanUseCase(mockRepo);
  });

  group('SendWakeOnLanUseCase & MagicPacketBuilder', () {
    test('normalizes varied MAC address formats and delegates to repository', () async {
      when(() => mockRepo.sendWakeOnLan(any())).thenAnswer(
        (_) async => const Right<Failure, void>(null),
      );

      final result = await useCase(
        const WakeOnLanRequest(
          macAddress: 'aa-bb.ccdd:eeff',
          broadcastIp: '192.168.1.255',
          port: 9,
        ),
      );

      expect(result, const Right<Failure, void>(null));
      final captured = verify(() => mockRepo.sendWakeOnLan(captureAny())).captured;
      final req = captured.single as WakeOnLanRequest;
      expect(req.macAddress, 'AA:BB:CC:DD:EE:FF');
      expect(req.broadcastIp, '192.168.1.255');
      expect(req.port, 9);
    });

    test('returns ValidationFailure on invalid MAC, broadcast IP, or port', () async {
      final badMac = await useCase(const WakeOnLanRequest(macAddress: 'ZZ:11'));
      expect(badMac.isLeft(), isTrue);
      badMac.match(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected Left'),
      );

      final badIp = await useCase(
        const WakeOnLanRequest(
          macAddress: 'AA:BB:CC:DD:EE:FF',
          broadcastIp: '999.1.1.1',
        ),
      );
      expect(badIp.isLeft(), isTrue);

      final badPort = await useCase(
        const WakeOnLanRequest(
          macAddress: 'AA:BB:CC:DD:EE:FF',
          port: 70000,
        ),
      );
      expect(badPort.isLeft(), isTrue);
      verifyNever(() => mockRepo.sendWakeOnLan(any()));
    });

    test('MagicPacketBuilder builds exact 102-byte WoL Magic Packet', () {
      final packet = MagicPacketBuilder.build('01:23:45:67:89:AB');

      expect(packet.length, 102);
      expect(packet.sublist(0, 6), [0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF]);

      for (var rep = 0; rep < 16; rep++) {
        final offset = 6 + rep * 6;
        expect(
          packet.sublist(offset, offset + 6),
          [0x01, 0x23, 0x45, 0x67, 0x89, 0xAB],
        );
      }
    });
  });
}
