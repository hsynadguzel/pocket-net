/// Pure domain request payload for dispatching a Wake-on-LAN Magic Packet.
class WakeOnLanRequest {
  const WakeOnLanRequest({
    required this.macAddress,
    this.broadcastIp = '255.255.255.255',
    this.port = 9,
  });

  final String macAddress;
  final String broadcastIp;
  final int port;

  WakeOnLanRequest copyWith({
    String? macAddress,
    String? broadcastIp,
    int? port,
  }) {
    return WakeOnLanRequest(
      macAddress: macAddress ?? this.macAddress,
      broadcastIp: broadcastIp ?? this.broadcastIp,
      port: port ?? this.port,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WakeOnLanRequest &&
        other.macAddress == macAddress &&
        other.broadcastIp == broadcastIp &&
        other.port == port;
  }

  @override
  int get hashCode => Object.hash(macAddress, broadcastIp, port);
}
