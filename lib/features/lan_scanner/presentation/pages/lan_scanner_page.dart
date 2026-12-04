import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/lan_scanner_providers.dart';
import '../providers/lan_scanner_state.dart';
import '../widgets/device_card.dart';
import '../widgets/device_detail_sheet.dart';
import '../widgets/wake_on_lan_dialog.dart';

/// Main page for Isolate-backed LAN device discovery, port scanning, and WoL.
class LanScannerPage extends ConsumerStatefulWidget {
  const LanScannerPage({super.key});

  @override
  ConsumerState<LanScannerPage> createState() => _LanScannerPageState();
}

class _LanScannerPageState extends ConsumerState<LanScannerPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted && ref.read(lanScannerProvider).subnet == null) {
        ref.read(lanScannerProvider.notifier).detectSubnet();
      }
    });
  }

  Future<void> _openWakeOnLanDialog(LanScannerState state) async {
    await showDialog<void>(
      context: context,
      builder: (_) => WakeOnLanDialog(
        defaultBroadcastIp:
            state.subnet?.broadcastAddress ?? '255.255.255.255',
        onSend: (mac, broadcastIp, port) {
          return ref
              .read(lanScannerProvider.notifier)
              .sendWakeOnLan(
                macAddress: mac,
                broadcastIp: broadcastIp,
                port: port,
              );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(lanScannerProvider);
    final notifier = ref.read(lanScannerProvider.notifier);

    ref.listen<String?>(
      lanScannerProvider.select((s) => s.noticeMessage),
      (_, notice) {
        if (notice != null && notice.isNotEmpty) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(notice),
                duration: const Duration(seconds: 3),
              ),
            );
          notifier.clearNotice();
        }
      },
    );

    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;
    final subnet = state.subnet;

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.wifi_rounded, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            subnet?.wifiName ?? 'Local Network Subnet',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subnet != null
                                ? '${subnet.cidrDisplay}  •  IP ${subnet.ipAddress}'
                                : (state.isDetectingSubnet
                                      ? 'Detecting Wi-Fi / LAN interface...'
                                      : 'No active local IPv4 subnet detected'),
                            style: AppTheme.monoStyle(
                              fontSize: 12,
                              color: secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Refresh local subnet',
                      onPressed: state.isDetectingSubnet
                          ? null
                          : notifier.detectSubnet,
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: state.isScanningSubnet
                          ? notifier.stopSubnetScan
                          : notifier.startSubnetScan,
                      icon: Icon(
                        state.isScanningSubnet
                            ? Icons.stop_rounded
                            : Icons.radar_rounded,
                        size: 18,
                      ),
                      label: Text(
                        state.isScanningSubnet ? 'Stop Scan' : 'Scan /24 LAN',
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _openWakeOnLanDialog(state),
                      icon: const Icon(
                        Icons.power_settings_new_rounded,
                        size: 18,
                      ),
                      label: const Text('Wake-on-LAN'),
                    ),
                  ],
                ),
                if (state.isScanningSubnet || state.totalHosts > 0) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: state.isScanningSubnet && state.scannedHosts == 0
                          ? null
                          : state.subnetProgress,
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${state.scannedHosts}/${state.totalHosts} hosts probed',
                        style: AppTheme.monoStyle(
                          fontSize: 11.5,
                          color: secondary,
                        ),
                      ),
                      Text(
                        '${state.devices.length} online',
                        style: AppTheme.monoStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        if (state.failure != null) ...[
          const SizedBox(height: 12),
          _LanFailureCard(failure: state.failure!),
        ],
        const SizedBox(height: 12),
        if (state.devices.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.lan_outlined,
                    size: 36,
                    color: secondary,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    state.isScanningSubnet
                        ? 'Scanning subnet inside background Isolate...'
                        : 'Tap "Scan /24 LAN" to discover active devices and open ports.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: secondary, fontSize: 13),
                  ),
                ],
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: state.devices.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final device = state.devices[index];
              return DeviceCard(
                device: device,
                onTap: () {
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => DeviceDetailSheet(device: device),
                  );
                },
              );
            },
          ),
      ],
    );
  }
}

class _LanFailureCard extends StatelessWidget {
  const _LanFailureCard({required this.failure});

  final Failure failure;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.error),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              failure.message,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
