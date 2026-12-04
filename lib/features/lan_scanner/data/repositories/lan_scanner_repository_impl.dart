import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/isolates/isolates.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/lan_scanner_repository.dart';
import '../datasources/lan_scan_workers.dart';
import '../datasources/mdns_resolver_service.dart';
import '../datasources/network_info_datasource.dart';
import '../datasources/wake_on_lan_datasource.dart';

@LazySingleton(as: LanScannerRepository)
class LanScannerRepositoryImpl implements LanScannerRepository {
  const LanScannerRepositoryImpl(
    this._networkInfoDataSource,
    this._isolateWorkerPool,
    this._mdnsResolverService,
    this._wakeOnLanDataSource,
  );

  final NetworkInfoDataSource _networkInfoDataSource;
  final IsolateWorkerPool _isolateWorkerPool;
  final MdnsResolverService _mdnsResolverService;
  final WakeOnLanDataSource _wakeOnLanDataSource;

  @override
  FutureEither<SubnetInfo> detectLocalSubnet() async {
    try {
      final subnet = await _networkInfoDataSource.detectLocalSubnet();
      return Right<Failure, SubnetInfo>(subnet);
    } catch (error) {
      return Left<Failure, SubnetInfo>(FailureMapper.fromException(error));
    }
  }

  @override
  StreamEither<NetworkDevice> scanSubnet({
    required SubnetInfo subnet,
    List<int> probePorts = OpenPortInfo.defaultDiscoveryPorts,
    Duration timeout = const Duration(milliseconds: 350),
    void Function(int completed, int total)? onProgress,
  }) async* {
    // Run mDNS discovery concurrently while the Worker Isolate scans TCP sockets.
    final mdnsCache = <String, String>{};
    unawaited(
      _mdnsResolverService.discoverHostnames().then((resolved) {
        mdnsCache.addAll(resolved);
      }),
    );

    final workerStream = _isolateWorkerPool
        .runStream<SubnetScanWorkerParams, NetworkDevice>(
          task: subnetScanWorkerTask,
          params: SubnetScanWorkerParams(
            hosts: subnet.hostAddresses,
            probePorts: probePorts,
            timeoutMs: timeout.inMilliseconds,
            localIp: subnet.ipAddress,
            gatewayIp: subnet.gatewayIp,
          ),
          maxSocketConcurrency: AsyncSemaphore.defaultMaxPermits,
          debugName: 'PocketNetLanScanner',
        );

    await for (final event in workerStream) {
      switch (event) {
        case IsolateData<NetworkDevice>(:final data):
          final mdnsName = mdnsCache[data.ipAddress];
          final enriched = (data.hostname == null && mdnsName != null)
              ? data.copyWith(hostname: mdnsName)
              : data;
          yield Right<Failure, NetworkDevice>(enriched);
        case IsolateProgress<NetworkDevice>(:final completed, :final total):
          onProgress?.call(completed, total);
        case IsolateErrorEvent<NetworkDevice>(:final message, :final code):
          yield Left<Failure, NetworkDevice>(
            IsolateFailure(message, code: code),
          );
        case IsolateReady<NetworkDevice>():
        case IsolateCompleted<NetworkDevice>():
          break;
      }
    }
  }

  @override
  StreamEither<OpenPortInfo> scanDevicePorts({
    required String ipAddress,
    required List<int> ports,
    Duration timeout = const Duration(milliseconds: 450),
    void Function(int completed, int total)? onProgress,
  }) async* {
    final workerStream = _isolateWorkerPool
        .runStream<PortScanWorkerParams, OpenPortInfo>(
          task: portScanWorkerTask,
          params: PortScanWorkerParams(
            ipAddress: ipAddress,
            ports: ports,
            timeoutMs: timeout.inMilliseconds,
          ),
          maxSocketConcurrency: AsyncSemaphore.defaultMaxPermits,
          debugName: 'PocketNetPortScanner',
        );

    await for (final event in workerStream) {
      switch (event) {
        case IsolateData<OpenPortInfo>(:final data):
          yield Right<Failure, OpenPortInfo>(data);
        case IsolateProgress<OpenPortInfo>(:final completed, :final total):
          onProgress?.call(completed, total);
        case IsolateErrorEvent<OpenPortInfo>(:final message, :final code):
          yield Left<Failure, OpenPortInfo>(
            IsolateFailure(message, code: code),
          );
        case IsolateReady<OpenPortInfo>():
        case IsolateCompleted<OpenPortInfo>():
          break;
      }
    }
  }

  @override
  FutureEither<void> sendWakeOnLan(WakeOnLanRequest request) async {
    try {
      await _wakeOnLanDataSource.sendMagicPacket(request);
      return const Right<Failure, void>(null);
    } catch (error) {
      return Left<Failure, void>(FailureMapper.fromException(error));
    }
  }
}
