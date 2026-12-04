import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../entities/wake_on_lan_request.dart';
import '../repositories/lan_scanner_repository.dart';

/// Validates a MAC address and Wake-on-LAN target, then sends a UDP Magic Packet.
@injectable
class SendWakeOnLanUseCase {
  const SendWakeOnLanUseCase(this._repository);

  final LanScannerRepository _repository;

  static final RegExp _ipv4Regex = RegExp(
    r'^(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)(\.(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)){3}$',
  );

  /// Parses a MAC address in common formats (`AA:BB:CC:DD:EE:FF`,
  /// `AA-BB-CC-DD-EE-FF`, `AABB.CCDD.EEFF`, `AABBCCDDEEFF`) into 6 bytes.
  static EitherFailure<List<int>> parseMacBytes(String rawMac) {
    final cleaned = rawMac.replaceAll(RegExp(r'[:\-\.\s]'), '').toUpperCase();
    if (!RegExp(r'^[0-9A-F]{12}$').hasMatch(cleaned)) {
      return const Left<Failure, List<int>>(
        ValidationFailure(
          'Enter a valid 48-bit MAC address (e.g. AA:BB:CC:DD:EE:FF)',
          field: 'macAddress',
          code: 'INVALID_MAC_ADDRESS',
        ),
      );
    }

    final bytes = List<int>.generate(
      6,
      (i) => int.parse(cleaned.substring(i * 2, i * 2 + 2), radix: 16),
      growable: false,
    );
    return Right<Failure, List<int>>(bytes);
  }

  /// Formats 6 MAC bytes into canonical colon-separated uppercase hex.
  static String formatMacBytes(List<int> bytes) {
    return bytes
        .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
        .join(':');
  }

  FutureEither<void> call(WakeOnLanRequest request) async {
    final macResult = parseMacBytes(request.macAddress);
    if (macResult.isLeft()) {
      return Left<Failure, void>(macResult.getLeft().toNullable()!);
    }

    final broadcast = request.broadcastIp.trim();
    if (!_ipv4Regex.hasMatch(broadcast)) {
      return const Left<Failure, void>(
        ValidationFailure(
          'Enter a valid IPv4 broadcast address (e.g. 255.255.255.255)',
          field: 'broadcastIp',
          code: 'INVALID_BROADCAST_IP',
        ),
      );
    }

    if (request.port < 1 || request.port > 65535) {
      return const Left<Failure, void>(
        ValidationFailure(
          'UDP port must be between 1 and 65535',
          field: 'port',
          code: 'INVALID_PORT',
        ),
      );
    }

    final canonicalMac = formatMacBytes(macResult.getRight().toNullable()!);
    return _repository.sendWakeOnLan(
      request.copyWith(macAddress: canonicalMac, broadcastIp: broadcast),
    );
  }
}
