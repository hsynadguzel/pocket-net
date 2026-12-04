import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/entities.dart';
import '../../domain/usecases/detect_local_subnet_usecase.dart';
import '../../domain/usecases/scan_device_ports_usecase.dart';
import '../../domain/usecases/scan_lan_subnet_usecase.dart';
import '../../domain/usecases/send_wake_on_lan_usecase.dart';
import 'lan_scanner_state.dart';

final detectLocalSubnetUseCaseProvider = Provider<DetectLocalSubnetUseCase>(
  (ref) => getIt<DetectLocalSubnetUseCase>(),
);

final scanLanSubnetUseCaseProvider = Provider<ScanLanSubnetUseCase>(
  (ref) => getIt<ScanLanSubnetUseCase>(),
);

final scanDevicePortsUseCaseProvider = Provider<ScanDevicePortsUseCase>(
  (ref) => getIt<ScanDevicePortsUseCase>(),
);

final sendWakeOnLanUseCaseProvider = Provider<SendWakeOnLanUseCase>(
  (ref) => getIt<SendWakeOnLanUseCase>(),
);

final lanScannerProvider =
    NotifierProvider<LanScannerNotifier, LanScannerState>(
      LanScannerNotifier.new,
    );

/// Coordinates subnet detection, isolate-backed LAN discovery, port scans, and
/// Wake-on-LAN dispatch.
class LanScannerNotifier extends Notifier<LanScannerState> {
  StreamSubscription<Either<Failure, NetworkDevice>>? _subnetScanSub;
  StreamSubscription<Either<Failure, OpenPortInfo>>? _portScanSub;

  @override
  LanScannerState build() {
    ref.onDispose(() {
      _subnetScanSub?.cancel();
      _portScanSub?.cancel();
    });
    return const LanScannerState();
  }

  void clearNotice() {
    state = state.copyWith(clearNotice: true);
  }

  Future<SubnetInfo?> detectSubnet() async {
    state = state.copyWith(isDetectingSubnet: true, clearFailure: true);
    final useCase = ref.read(detectLocalSubnetUseCaseProvider);
    final result = await useCase();

    return result.match(
      (failure) {
        state = state.copyWith(
          isDetectingSubnet: false,
          failure: failure,
        );
        return null;
      },
      (subnet) {
        state = state.copyWith(
          isDetectingSubnet: false,
          subnet: subnet,
          clearFailure: true,
        );
        return subnet;
      },
    );
  }

  Future<void> startSubnetScan() async {
    await stopSubnetScan();

    final subnet = state.subnet ?? await detectSubnet();
    if (subnet == null) return;

    final totalHosts = subnet.hostAddresses.length;
    state = state.copyWith(
      isScanningSubnet: true,
      scannedHosts: 0,
      totalHosts: totalHosts,
      devices: const [],
      clearFailure: true,
      clearNotice: true,
    );

    final useCase = ref.read(scanLanSubnetUseCaseProvider);
    final stream = useCase(
      subnet: subnet,
      onProgress: (completed, total) {
        state = state.copyWith(scannedHosts: completed, totalHosts: total);
      },
    );

    _subnetScanSub = stream.listen(
      (either) {
        either.match(
          (failure) {
            state = state.copyWith(failure: failure);
          },
          (device) {
            final updated = List<NetworkDevice>.from(state.devices);
            final existingIdx = updated.indexWhere(
              (d) => d.ipAddress == device.ipAddress,
            );
            if (existingIdx >= 0) {
              updated[existingIdx] = device;
            } else {
              updated.add(device);
            }
            updated.sort((a, b) => a.lastOctet.compareTo(b.lastOctet));
            state = state.copyWith(devices: updated);
          },
        );
      },
      onError: (Object error) {
        state = state.copyWith(
          isScanningSubnet: false,
          failure: IsolateFailure(error.toString()),
        );
      },
      onDone: () {
        state = state.copyWith(
          isScanningSubnet: false,
          scannedHosts: state.totalHosts,
        );
      },
    );
  }

  Future<void> stopSubnetScan() async {
    await _subnetScanSub?.cancel();
    _subnetScanSub = null;
    if (state.isScanningSubnet) {
      state = state.copyWith(isScanningSubnet: false);
    }
  }

  Future<void> startPortScan({
    required String ipAddress,
    List<int> ports = OpenPortInfo.commonScanPorts,
  }) async {
    await stopPortScan();

    state = state.copyWith(
      selectedDeviceIp: ipAddress,
      isScanningPorts: true,
      scannedPortsCount: 0,
      totalPortsCount: ports.length,
      portScanResults: const [],
      clearFailure: true,
    );

    final useCase = ref.read(scanDevicePortsUseCaseProvider);
    final stream = useCase(
      ipAddress: ipAddress,
      ports: ports,
      onProgress: (completed, total) {
        state = state.copyWith(
          scannedPortsCount: completed,
          totalPortsCount: total,
        );
      },
    );

    _portScanSub = stream.listen(
      (either) {
        either.match(
          (failure) {
            state = state.copyWith(failure: failure);
          },
          (openPort) {
            final updated = List<OpenPortInfo>.from(state.portScanResults)
              ..removeWhere((p) => p.port == openPort.port)
              ..add(openPort)
              ..sort((a, b) => a.port.compareTo(b.port));

            // Merge newly discovered open ports onto the device card too.
            final devices = state.devices
                .map(
                  (d) => d.ipAddress == ipAddress
                      ? d.copyWith(openPorts: updated)
                      : d,
                )
                .toList(growable: false);

            state = state.copyWith(
              portScanResults: updated,
              devices: devices,
            );
          },
        );
      },
      onError: (Object error) {
        state = state.copyWith(
          isScanningPorts: false,
          failure: IsolateFailure(error.toString()),
        );
      },
      onDone: () {
        state = state.copyWith(
          isScanningPorts: false,
          scannedPortsCount: state.totalPortsCount,
        );
      },
    );
  }

  Future<void> stopPortScan() async {
    await _portScanSub?.cancel();
    _portScanSub = null;
    if (state.isScanningPorts) {
      state = state.copyWith(isScanningPorts: false);
    }
  }

  Future<bool> sendWakeOnLan({
    required String macAddress,
    String? broadcastIp,
    int port = 9,
  }) async {
    state = state.copyWith(isSendingWol: true, clearFailure: true);
    final targetBroadcast =
        broadcastIp ?? state.subnet?.broadcastAddress ?? '255.255.255.255';

    final useCase = ref.read(sendWakeOnLanUseCaseProvider);
    final result = await useCase(
      WakeOnLanRequest(
        macAddress: macAddress,
        broadcastIp: targetBroadcast,
        port: port,
      ),
    );

    return result.match(
      (failure) {
        state = state.copyWith(isSendingWol: false, failure: failure);
        return false;
      },
      (_) {
        state = state.copyWith(
          isSendingWol: false,
          clearFailure: true,
          noticeMessage:
              'Magic Packet sent to $macAddress via $targetBroadcast:$port',
        );
        return true;
      },
    );
  }
}
