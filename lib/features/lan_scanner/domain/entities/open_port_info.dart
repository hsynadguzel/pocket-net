/// Represents an open TCP port discovered on a LAN device.
class OpenPortInfo {
  const OpenPortInfo({
    required this.port,
    required this.serviceName,
    this.latencyMs,
  });

  final int port;
  final String serviceName;
  final int? latencyMs;

  /// Common network service ports probed by default during discovery & scans.
  static const List<int> defaultDiscoveryPorts = <int>[
    22,
    80,
    443,
    445,
    548,
    631,
    3306,
    3389,
    5432,
    8080,
  ];

  /// Extended list of well-known developer & infrastructure TCP ports.
  static const List<int> commonScanPorts = <int>[
    21,
    22,
    23,
    25,
    53,
    80,
    110,
    139,
    143,
    443,
    445,
    548,
    554,
    631,
    1433,
    1883,
    3000,
    3306,
    3389,
    5000,
    5432,
    5900,
    6379,
    8000,
    8080,
    8443,
    8888,
    9000,
    9090,
    27017,
  ];

  static const Map<int, String> _knownServices = <int, String>{
    20: 'FTP-Data',
    21: 'FTP',
    22: 'SSH',
    23: 'Telnet',
    25: 'SMTP',
    53: 'DNS',
    80: 'HTTP',
    110: 'POP3',
    111: 'RPCBind',
    135: 'MSRPC',
    139: 'NetBIOS',
    143: 'IMAP',
    443: 'HTTPS',
    445: 'SMB',
    548: 'AFP',
    554: 'RTSP',
    631: 'IPP/Printer',
    993: 'IMAPS',
    995: 'POP3S',
    1433: 'MSSQL',
    1883: 'MQTT',
    3000: 'Dev/Node',
    3306: 'MySQL',
    3389: 'RDP',
    5000: 'UPnP/API',
    5432: 'PostgreSQL',
    5900: 'VNC',
    6379: 'Redis',
    8000: 'HTTP-Dev',
    8080: 'HTTP-Alt',
    8443: 'HTTPS-Alt',
    8888: 'HTTP-Proxy',
    9000: 'Portainer/Sonar',
    9090: 'Prometheus',
    27017: 'MongoDB',
  };

  /// Maps a TCP port number to a human-readable service name.
  static String resolveServiceName(int port) {
    return _knownServices[port] ?? 'TCP-$port';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OpenPortInfo &&
        other.port == port &&
        other.serviceName == serviceName &&
        other.latencyMs == latencyMs;
  }

  @override
  int get hashCode => Object.hash(port, serviceName, latencyMs);
}
