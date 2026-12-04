import 'dart:async';
import 'dart:io';

import '../../../../core/isolates/isolate_worker_pool.dart';
import '../../domain/entities/network_device.dart';
import '../../domain/entities/open_port_info.dart';

/// SendPort-safe parameters passed into [subnetScanWorkerTask].
class SubnetScanWorkerParams {
  const SubnetScanWorkerParams({
    required this.hosts,
    required this.probePorts,
    required this.timeoutMs,
    required this.localIp,
    this.gatewayIp,
  });

  final List<String> hosts;
  final List<int> probePorts;
  final int timeoutMs;
  final String localIp;
  final String? gatewayIp;
}

/// SendPort-safe parameters passed into [portScanWorkerTask].
class PortScanWorkerParams {
  const PortScanWorkerParams({
    required this.ipAddress,
    required this.ports,
    required this.timeoutMs,
  });

  final String ipAddress;
  final List<int> ports;
  final int timeoutMs;
}

/// Top-level worker isolate entry point for `/24` LAN host discovery.
///
/// Every TCP socket probe acquires a permit from `context.semaphore` (capped
/// at 32 concurrent connections by default) to avoid OS file-descriptor
/// exhaustion (`EMFILE`). Discovered hosts are streamed immediately via
/// `context.emitData` (`SendPort`).
Future<void> subnetScanWorkerTask(
  WorkerIsolateContext<SubnetScanWorkerParams, NetworkDevice> context,
) async {
  final params = context.params;
  final hosts = params.hosts;
  final timeout = Duration(milliseconds: params.timeoutMs);
  final ports = params.probePorts.isEmpty
      ? OpenPortInfo.defaultDiscoveryPorts
      : params.probePorts;

  var completed = 0;

  await Future.wait(
    hosts.map((ip) async {
      if (context.isCancelled) return;

      final device = await _probeHost(
        ip: ip,
        ports: ports,
        timeout: timeout,
        localIp: params.localIp,
        gatewayIp: params.gatewayIp,
        context: context,
      );

      if (context.isCancelled) return;

      completed++;
      if (device != null) {
        context.emitData(device);
      }
      context.emitProgress(completed, hosts.length);
    }),
  );
}

Future<NetworkDevice?> _probeHost({
  required String ip,
  required List<int> ports,
  required Duration timeout,
  required String localIp,
  required String? gatewayIp,
  required WorkerIsolateContext<SubnetScanWorkerParams, NetworkDevice> context,
}) async {
  final isLocal = ip == localIp;
  final isGateway = gatewayIp != null && ip == gatewayIp;
  final openPorts = <OpenPortInfo>[];
  var responded = isLocal;
  int? bestLatency;

  // Probe ports for this host; each socket attempt is strictly bounded by
  // the isolate's 32-permit AsyncSemaphore.
  final probeFutures = ports.map((port) async {
    if (context.isCancelled) return;

    final outcome = await context.semaphore.withPermit(
      () => _probeTcpPort(ip: ip, port: port, timeout: timeout),
    );

    if (outcome.isAlive) {
      responded = true;
      if (outcome.latencyMs != null &&
          (bestLatency == null || outcome.latencyMs! < bestLatency!)) {
        bestLatency = outcome.latencyMs;
      }
    }
    if (outcome.openPort != null) {
      openPorts.add(outcome.openPort!);
    }
  });

  await Future.wait(probeFutures);

  if (!responded || context.isCancelled) {
    return null;
  }

  openPorts.sort((a, b) => a.port.compareTo(b.port));

  String? hostname;
  try {
    final reversed = await InternetAddress(ip).reverse().timeout(
      const Duration(milliseconds: 250),
    );
    if (reversed.host.isNotEmpty && reversed.host != ip) {
      hostname = reversed.host;
    }
  } catch (_) {
    // Reverse DNS is optional; mDNS enrichment may still resolve the hostname.
  }

  return NetworkDevice(
    ipAddress: ip,
    hostname: hostname,
    latencyMs: isLocal ? 0 : bestLatency,
    openPorts: List<OpenPortInfo>.unmodifiable(openPorts),
    isLocalDevice: isLocal,
    isGateway: isGateway,
    discoveredAt: DateTime.now(),
  );
}

/// Top-level worker isolate entry point for targeted TCP port scanning.
///
/// Uses `context.semaphore` (32 concurrent sockets max) and streams every
/// open [OpenPortInfo] immediately back to the main isolate.
Future<void> portScanWorkerTask(
  WorkerIsolateContext<PortScanWorkerParams, OpenPortInfo> context,
) async {
  final params = context.params;
  final ports = params.ports;
  final timeout = Duration(milliseconds: params.timeoutMs);
  var completed = 0;

  await Future.wait(
    ports.map((port) async {
      if (context.isCancelled) return;

      final outcome = await context.semaphore.withPermit(
        () => _probeTcpPort(
          ip: params.ipAddress,
          port: port,
          timeout: timeout,
        ),
      );

      if (context.isCancelled) return;

      completed++;
      if (outcome.openPort != null) {
        context.emitData(outcome.openPort!);
      }
      context.emitProgress(completed, ports.length);
    }),
  );
}

Future<({bool isAlive, int? latencyMs, OpenPortInfo? openPort})> _probeTcpPort({
  required String ip,
  required int port,
  required Duration timeout,
}) async {
  final sw = Stopwatch()..start();
  try {
    final socket = await Socket.connect(ip, port, timeout: timeout);
    sw.stop();
    socket.destroy();
    final ms = sw.elapsedMilliseconds;
    return (
      isAlive: true,
      latencyMs: ms,
      openPort: OpenPortInfo(
        port: port,
        serviceName: OpenPortInfo.resolveServiceName(port),
        latencyMs: ms,
      ),
    );
  } on SocketException catch (e) {
    sw.stop();
    // ECONNREFUSED (61 on Darwin, 111 on Linux/Android, 10061 on Windows)
    // indicates the remote host actively sent a TCP RST and is alive on the LAN.
    final code = e.osError?.errorCode;
    final isRefused = code == 61 || code == 111 || code == 10061;
    return (
      isAlive: isRefused,
      latencyMs: isRefused ? sw.elapsedMilliseconds : null,
      openPort: null,
    );
  } catch (_) {
    sw.stop();
    return (isAlive: false, latencyMs: null, openPort: null);
  }
}
