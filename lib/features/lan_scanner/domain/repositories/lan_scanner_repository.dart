import '../../../../core/error/failures.dart';
import '../entities/entities.dart';

/// Contract for local subnet detection, isolate-backed LAN scanning, port
/// probing, and Wake-on-LAN packet transmission.
abstract interface class LanScannerRepository {
  /// Detects the device's active local Wi-Fi/LAN IPv4 subnet configuration.
  FutureEither<SubnetInfo> detectLocalSubnet();

  /// Scans all host addresses in [subnet] using a background worker isolate
  /// bounded by a 32-connection semaphore and streams discovered devices.
  StreamEither<NetworkDevice> scanSubnet({
    required SubnetInfo subnet,
    List<int> probePorts = OpenPortInfo.defaultDiscoveryPorts,
    Duration timeout = const Duration(milliseconds: 350),
    void Function(int completed, int total)? onProgress,
  });

  /// Scans [ports] on [ipAddress] using a background worker isolate bounded by
  /// a 32-connection semaphore and streams open ports as they respond.
  StreamEither<OpenPortInfo> scanDevicePorts({
    required String ipAddress,
    required List<int> ports,
    Duration timeout = const Duration(milliseconds: 450),
    void Function(int completed, int total)? onProgress,
  });

  /// Sends a 102-byte Wake-on-LAN Magic Packet over UDP.
  FutureEither<void> sendWakeOnLan(WakeOnLanRequest request);
}
