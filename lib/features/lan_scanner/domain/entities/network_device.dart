import 'open_port_info.dart';

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Pure domain entity describing an active host discovered on the local LAN.
class NetworkDevice {
  const NetworkDevice({
    required this.ipAddress,
    this.hostname,
    this.macAddress,
    this.latencyMs,
    this.openPorts = const [],
    this.isLocalDevice = false,
    this.isGateway = false,
    required this.discoveredAt,
  });

  final String ipAddress;
  final String? hostname;
  final String? macAddress;
  final int? latencyMs;
  final List<OpenPortInfo> openPorts;
  final bool isLocalDevice;
  final bool isGateway;
  final DateTime discoveredAt;

  /// Numeric last IPv4 octet used for deterministic IP-order sorting.
  int get lastOctet {
    final parts = ipAddress.split('.');
    if (parts.length != 4) return 0;
    return int.tryParse(parts[3]) ?? 0;
  }

  NetworkDevice copyWith({
    String? ipAddress,
    String? hostname,
    String? macAddress,
    int? latencyMs,
    List<OpenPortInfo>? openPorts,
    bool? isLocalDevice,
    bool? isGateway,
    DateTime? discoveredAt,
  }) {
    return NetworkDevice(
      ipAddress: ipAddress ?? this.ipAddress,
      hostname: hostname ?? this.hostname,
      macAddress: macAddress ?? this.macAddress,
      latencyMs: latencyMs ?? this.latencyMs,
      openPorts: openPorts ?? this.openPorts,
      isLocalDevice: isLocalDevice ?? this.isLocalDevice,
      isGateway: isGateway ?? this.isGateway,
      discoveredAt: discoveredAt ?? this.discoveredAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NetworkDevice &&
        other.ipAddress == ipAddress &&
        other.hostname == hostname &&
        other.macAddress == macAddress &&
        other.latencyMs == latencyMs &&
        _listEquals(other.openPorts, openPorts) &&
        other.isLocalDevice == isLocalDevice &&
        other.isGateway == isGateway &&
        other.discoveredAt == discoveredAt;
  }

  @override
  int get hashCode => Object.hash(
    ipAddress,
    hostname,
    macAddress,
    latencyMs,
    Object.hashAll(openPorts),
    isLocalDevice,
    isGateway,
    discoveredAt,
  );
}
