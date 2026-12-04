import 'dart:io';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';

import '../../domain/entities/wake_on_lan_request.dart';
import '../../domain/usecases/send_wake_on_lan_usecase.dart';

/// Constructs standard 102-byte Wake-on-LAN Magic Packets.
abstract final class MagicPacketBuilder {
  /// Returns 6 bytes of `0xFF` followed by 16 repetitions of the 6-byte MAC.
  static Uint8List build(String macAddress) {
    final macResult = SendWakeOnLanUseCase.parseMacBytes(macAddress);
    final macBytes = macResult.getOrElse(
      (failure) => throw FormatException(failure.message),
    );

    final packet = Uint8List(102);
    for (var i = 0; i < 6; i++) {
      packet[i] = 0xFF;
    }
    for (var rep = 0; rep < 16; rep++) {
      final offset = 6 + rep * 6;
      for (var j = 0; j < 6; j++) {
        packet[offset + j] = macBytes[j];
      }
    }
    return packet;
  }
}

/// Dispatches Wake-on-LAN Magic Packets over UDP.
abstract interface class WakeOnLanDataSource {
  Future<void> sendMagicPacket(WakeOnLanRequest request);
}

/// `RawDatagramSocket` implementation transmitting UDP Magic Packets (port 9).
@LazySingleton(as: WakeOnLanDataSource)
class RawDatagramWakeOnLanDataSource implements WakeOnLanDataSource {
  const RawDatagramWakeOnLanDataSource();

  @override
  Future<void> sendMagicPacket(WakeOnLanRequest request) async {
    final packet = MagicPacketBuilder.build(request.macAddress);
    final targetAddress = InternetAddress(request.broadcastIp);

    final socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
    try {
      socket.broadcastEnabled = true;
      final sentBytes = socket.send(packet, targetAddress, request.port);
      if (sentBytes != packet.length) {
        throw SocketException(
          'Incomplete Wake-on-LAN packet transmission ($sentBytes/${packet.length} bytes)',
          address: targetAddress,
          port: request.port,
        );
      }
    } finally {
      socket.close();
    }
  }
}
