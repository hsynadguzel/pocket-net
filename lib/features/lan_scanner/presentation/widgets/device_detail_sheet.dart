import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/entities.dart';
import '../../domain/usecases/scan_device_ports_usecase.dart';
import '../providers/lan_scanner_providers.dart';

/// Bottom sheet for targeted Isolate TCP port scanning and Wake-on-LAN on a host.
class DeviceDetailSheet extends ConsumerStatefulWidget {
  const DeviceDetailSheet({
    super.key,
    required this.device,
  });

  final NetworkDevice device;

  @override
  ConsumerState<DeviceDetailSheet> createState() => _DeviceDetailSheetState();
}

class _DeviceDetailSheetState extends ConsumerState<DeviceDetailSheet> {
  final TextEditingController _customPortsController = TextEditingController(
    text: '21,22,80,443,3306,5432,8080',
  );
  final TextEditingController _macController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _macController.text = widget.device.macAddress ?? '';
  }

  @override
  void dispose() {
    _customPortsController.dispose();
    _macController.dispose();
    super.dispose();
  }

  void _scanCustomPorts() {
    final parsed = ScanDevicePortsUseCase.parsePortExpression(
      _customPortsController.text,
    );
    parsed.match(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message)),
        );
      },
      (ports) {
        ref
            .read(lanScannerProvider.notifier)
            .startPortScan(ipAddress: widget.device.ipAddress, ports: ports);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(lanScannerProvider);
    final notifier = ref.read(lanScannerProvider.notifier);
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;

    final activePorts = state.selectedDeviceIp == widget.device.ipAddress
        ? state.portScanResults
        : widget.device.openPorts;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.dns_rounded, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.device.ipAddress,
                          style: AppTheme.monoStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (widget.device.hostname != null)
                          Text(
                            widget.device.hostname!,
                            style: TextStyle(fontSize: 12.5, color: secondary),
                          ),
                      ],
                    ),
                  ),
                  if (state.isScanningPorts)
                    TextButton(
                      onPressed: notifier.stopPortScan,
                      child: const Text('Stop'),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'TCP Port Scanner (Isolate • 32-Socket Semaphore)',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: state.isScanningPorts
                        ? null
                        : () => notifier.startPortScan(
                            ipAddress: widget.device.ipAddress,
                            ports: OpenPortInfo.commonScanPorts,
                          ),
                    icon: const Icon(Icons.radar_rounded, size: 16),
                    label: const Text('Common Ports (30)'),
                  ),
                  OutlinedButton(
                    onPressed: state.isScanningPorts
                        ? null
                        : () => notifier.startPortScan(
                            ipAddress: widget.device.ipAddress,
                            ports: List<int>.generate(1024, (i) => i + 1),
                          ),
                    child: const Text('Scan 1-1024'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customPortsController,
                      style: AppTheme.monoStyle(fontSize: 12.5),
                      decoration: const InputDecoration(
                        labelText: 'Custom Ports / Range',
                        hintText: '22,80,443,8000-8090',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonal(
                    onPressed: state.isScanningPorts ? null : _scanCustomPorts,
                    child: const Text('Scan'),
                  ),
                ],
              ),
              if (state.isScanningPorts) ...[
                const SizedBox(height: 10),
                LinearProgressIndicator(value: state.portScanProgress),
                const SizedBox(height: 4),
                Text(
                  'Probed ${state.scannedPortsCount}/${state.totalPortsCount} ports...',
                  style: AppTheme.monoStyle(fontSize: 11, color: secondary),
                ),
              ],
              const SizedBox(height: 12),
              if (activePorts.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    state.isScanningPorts
                        ? 'Listening for open ports...'
                        : 'No open TCP ports detected yet.',
                    style: TextStyle(color: secondary, fontSize: 12.5),
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final port in activePorts)
                      Chip(
                        label: Text(
                          '${port.port} • ${port.serviceName}'
                          '${port.latencyMs != null ? ' (${port.latencyMs}ms)' : ''}',
                          style: AppTheme.monoStyle(
                            fontSize: 11.5,
                            color: AppColors.success,
                          ),
                        ),
                      ),
                  ],
                ),
              const Divider(height: 24),
              const Text(
                'Wake-on-LAN (UDP Port 9)',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _macController,
                      style: AppTheme.monoStyle(fontSize: 13),
                      decoration: const InputDecoration(
                        labelText: 'Target MAC Address',
                        hintText: 'AA:BB:CC:DD:EE:FF',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: state.isSendingWol
                        ? null
                        : () => notifier.sendWakeOnLan(
                            macAddress: _macController.text,
                          ),
                    icon: const Icon(Icons.power_settings_new_rounded, size: 16),
                    label: const Text('Wake'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
