import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:network_info_plus/network_info_plus.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/subnet_info.dart';

/// Reads the device's local Wi-Fi / LAN IPv4 address, netmask, and gateway.
abstract interface class NetworkInfoDataSource {
  Future<SubnetInfo> detectLocalSubnet();
}

@LazySingleton(as: NetworkInfoDataSource)
class PlatformNetworkInfoDataSource implements NetworkInfoDataSource {
  PlatformNetworkInfoDataSource({NetworkInfo? networkInfo})
    : _networkInfo = networkInfo ?? NetworkInfo();

  final NetworkInfo _networkInfo;

  @override
  Future<SubnetInfo> detectLocalSubnet() async {
    String? wifiIp;
    String? submask;
    String? gateway;
    String? wifiName;

    try {
      wifiIp = await _networkInfo.getWifiIP();
      submask = await _networkInfo.getWifiSubmask();
      gateway = await _networkInfo.getWifiGatewayIP();
      wifiName = await _networkInfo.getWifiName();
    } catch (_) {
      // Fall back to NetworkInterface inspection if platform channel fails.
    }

    if (wifiIp == null || !_isValidPrivateOrLanIpv4(wifiIp)) {
      wifiIp = await _findActiveInterfaceIpv4();
    }

    if (wifiIp == null || wifiIp.isEmpty) {
      throw const NetworkException(
        'No active local Wi-Fi or LAN IPv4 connection detected',
        code: 'NO_LOCAL_NETWORK',
      );
    }

    final cleanSsid = wifiName?.replaceAll('"', '').trim();
    final derivedGateway =
        (gateway != null && gateway.isNotEmpty) ? gateway : _guessGateway(wifiIp);

    return SubnetInfo(
      ipAddress: wifiIp,
      subnetMask: (submask != null && submask.isNotEmpty)
          ? submask
          : '255.255.255.0',
      gatewayIp: derivedGateway,
      wifiName: (cleanSsid != null && cleanSsid.isNotEmpty) ? cleanSsid : null,
    );
  }

  static Future<String?> _findActiveInterfaceIpv4() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );
      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          if (!addr.isLoopback && _isValidPrivateOrLanIpv4(addr.address)) {
            return addr.address;
          }
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  static bool _isValidPrivateOrLanIpv4(String ip) {
    final parts = ip.split('.');
    if (parts.length != 4) return false;
    final first = int.tryParse(parts[0]);
    final second = int.tryParse(parts[1]);
    if (first == null || second == null) return false;
    // RFC1918 private ranges + link-local fallback avoidance
    if (first == 10) return true;
    if (first == 172 && second >= 16 && second <= 31) return true;
    if (first == 192 && second == 168) return true;
    return false;
  }

  static String? _guessGateway(String ip) {
    final parts = ip.split('.');
    if (parts.length != 4) return null;
    return '${parts[0]}.${parts[1]}.${parts[2]}.1';
  }
}
