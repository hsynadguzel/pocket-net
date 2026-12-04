/// Pure domain representation of the active local Wi-Fi/LAN IPv4 subnet.
class SubnetInfo {
  const SubnetInfo({
    required this.ipAddress,
    this.subnetMask = '255.255.255.0',
    this.gatewayIp,
    this.wifiName,
  });

  final String ipAddress;
  final String subnetMask;
  final String? gatewayIp;
  final String? wifiName;

  /// Returns the `/24` prefix (e.g. `192.168.1`) derived from [ipAddress].
  String get cidrPrefix {
    final parts = ipAddress.split('.');
    if (parts.length != 4) return '';
    return '${parts[0]}.${parts[1]}.${parts[2]}';
  }

  /// Human-readable `/24` subnet notation (e.g. `192.168.1.0/24`).
  String get cidrDisplay {
    final prefix = cidrPrefix;
    return prefix.isEmpty ? ipAddress : '$prefix.0/24';
  }

  /// Broadcast address for this `/24` subnet (e.g. `192.168.1.255`).
  String get broadcastAddress {
    final prefix = cidrPrefix;
    return prefix.isEmpty ? '255.255.255.255' : '$prefix.255';
  }

  /// Generates all usable host IPv4 addresses (`x.x.x.1` .. `x.x.x.254`).
  List<String> get hostAddresses {
    final prefix = cidrPrefix;
    if (prefix.isEmpty) return const [];
    return List<String>.generate(
      254,
      (index) => '$prefix.${index + 1}',
      growable: false,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SubnetInfo &&
        other.ipAddress == ipAddress &&
        other.subnetMask == subnetMask &&
        other.gatewayIp == gatewayIp &&
        other.wifiName == wifiName;
  }

  @override
  int get hashCode => Object.hash(ipAddress, subnetMask, gatewayIp, wifiName);
}
