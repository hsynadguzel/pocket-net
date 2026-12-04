import '../../../../core/error/failures.dart';
import '../../domain/entities/entities.dart';

/// Immutable UI state for the Isolate-powered LAN Scanner & Wake-on-LAN module.
class LanScannerState {
  const LanScannerState({
    this.subnet,
    this.isDetectingSubnet = false,
    this.isScanningSubnet = false,
    this.scannedHosts = 0,
    this.totalHosts = 0,
    this.devices = const [],
    this.selectedDeviceIp,
    this.isScanningPorts = false,
    this.scannedPortsCount = 0,
    this.totalPortsCount = 0,
    this.portScanResults = const [],
    this.isSendingWol = false,
    this.failure,
    this.noticeMessage,
  });

  final SubnetInfo? subnet;
  final bool isDetectingSubnet;
  final bool isScanningSubnet;
  final int scannedHosts;
  final int totalHosts;
  final List<NetworkDevice> devices;

  final String? selectedDeviceIp;
  final bool isScanningPorts;
  final int scannedPortsCount;
  final int totalPortsCount;
  final List<OpenPortInfo> portScanResults;

  final bool isSendingWol;
  final Failure? failure;
  final String? noticeMessage;

  double get subnetProgress =>
      totalHosts <= 0 ? 0.0 : (scannedHosts / totalHosts).clamp(0.0, 1.0);

  double get portScanProgress => totalPortsCount <= 0
      ? 0.0
      : (scannedPortsCount / totalPortsCount).clamp(0.0, 1.0);

  LanScannerState copyWith({
    SubnetInfo? subnet,
    bool? isDetectingSubnet,
    bool? isScanningSubnet,
    int? scannedHosts,
    int? totalHosts,
    List<NetworkDevice>? devices,
    String? selectedDeviceIp,
    bool clearSelectedDevice = false,
    bool? isScanningPorts,
    int? scannedPortsCount,
    int? totalPortsCount,
    List<OpenPortInfo>? portScanResults,
    bool? isSendingWol,
    Failure? failure,
    bool clearFailure = false,
    String? noticeMessage,
    bool clearNotice = false,
  }) {
    return LanScannerState(
      subnet: subnet ?? this.subnet,
      isDetectingSubnet: isDetectingSubnet ?? this.isDetectingSubnet,
      isScanningSubnet: isScanningSubnet ?? this.isScanningSubnet,
      scannedHosts: scannedHosts ?? this.scannedHosts,
      totalHosts: totalHosts ?? this.totalHosts,
      devices: devices ?? this.devices,
      selectedDeviceIp: clearSelectedDevice
          ? null
          : (selectedDeviceIp ?? this.selectedDeviceIp),
      isScanningPorts: isScanningPorts ?? this.isScanningPorts,
      scannedPortsCount: scannedPortsCount ?? this.scannedPortsCount,
      totalPortsCount: totalPortsCount ?? this.totalPortsCount,
      portScanResults: portScanResults ?? this.portScanResults,
      isSendingWol: isSendingWol ?? this.isSendingWol,
      failure: clearFailure ? null : (failure ?? this.failure),
      noticeMessage: clearNotice ? null : (noticeMessage ?? this.noticeMessage),
    );
  }
}
