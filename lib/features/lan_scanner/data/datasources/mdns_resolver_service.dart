import 'dart:async';
import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:multicast_dns/multicast_dns.dart';

/// Resolves mDNS / Bonjour `.local` hostnames to IPv4 addresses on the LAN.
abstract interface class MdnsResolverService {
  Future<Map<String, String>> discoverHostnames({
    Duration timeout = const Duration(milliseconds: 1200),
  });
}

@LazySingleton(as: MdnsResolverService)
class MulticastDnsResolverService implements MdnsResolverService {
  const MulticastDnsResolverService();

  static const List<String> _serviceTypes = <String>[
    '_services._dns-sd._udp.local',
    '_workstation._tcp.local',
    '_http._tcp.local',
    '_ssh._tcp.local',
    '_smb._tcp.local',
    '_airplay._tcp.local',
    '_companion-link._tcp.local',
  ];

  @override
  Future<Map<String, String>> discoverHostnames({
    Duration timeout = const Duration(milliseconds: 1200),
  }) async {
    final ipToHostname = <String, String>{};
    final client = MDnsClient(
      rawDatagramSocketFactory: (
        dynamic host,
        int port, {
        bool reuseAddress = true,
        bool reusePort = true,
        int ttl = 1,
      }) {
        return RawDatagramSocket.bind(
          host,
          port,
          reuseAddress: reuseAddress,
          reusePort: Platform.isAndroid ? false : reusePort,
          ttl: ttl,
        );
      },
    );

    try {
      await client.start();

      final targets = <String>{};
      final deadline = DateTime.now().add(timeout);

      Duration remaining() {
        final left = deadline.difference(DateTime.now());
        return left.isNegative ? Duration.zero : left;
      }

      for (final serviceType in _serviceTypes) {
        if (remaining() == Duration.zero) break;
        await for (final ptr in client.lookup<PtrResourceRecord>(
          ResourceRecordQuery.serverPointer(serviceType),
          timeout: const Duration(milliseconds: 250),
        )) {
          if (ptr.domainName.endsWith('.local')) {
            if (serviceType == '_services._dns-sd._udp.local') {
              await for (final instancePtr in client.lookup<PtrResourceRecord>(
                ResourceRecordQuery.serverPointer(ptr.domainName),
                timeout: const Duration(milliseconds: 200),
              )) {
                targets.add(instancePtr.domainName);
              }
            } else {
              targets.add(ptr.domainName);
            }
          }
        }
      }

      final hostTargets = <String>{};
      for (final instance in targets) {
        if (remaining() == Duration.zero) break;
        await for (final srv in client.lookup<SrvResourceRecord>(
          ResourceRecordQuery.service(instance),
          timeout: const Duration(milliseconds: 200),
        )) {
          if (srv.target.isNotEmpty) {
            hostTargets.add(srv.target);
          }
        }
      }

      for (final host in hostTargets) {
        if (remaining() == Duration.zero) break;
        await for (final ipRecord in client.lookup<IPAddressResourceRecord>(
          ResourceRecordQuery.addressIPv4(host),
          timeout: const Duration(milliseconds: 200),
        )) {
          final cleanName = host.endsWith('.')
              ? host.substring(0, host.length - 1)
              : host;
          ipToHostname[ipRecord.address.address] = cleanName;
        }
      }
    } catch (_) {
      // mDNS discovery is best-effort enrichment; ignore socket/multicast errors.
    } finally {
      client.stop();
    }

    return ipToHostname;
  }
}
