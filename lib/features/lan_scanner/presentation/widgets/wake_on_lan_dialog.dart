import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

/// Standalone modal dialog for dispatching a Wake-on-LAN Magic Packet.
class WakeOnLanDialog extends StatefulWidget {
  const WakeOnLanDialog({
    super.key,
    required this.defaultBroadcastIp,
    required this.onSend,
  });

  final String defaultBroadcastIp;
  final Future<bool> Function(String mac, String broadcastIp, int port) onSend;

  @override
  State<WakeOnLanDialog> createState() => _WakeOnLanDialogState();
}

class _WakeOnLanDialogState extends State<WakeOnLanDialog> {
  final TextEditingController _macController = TextEditingController();
  late final TextEditingController _broadcastController;
  final TextEditingController _portController = TextEditingController(
    text: '9',
  );
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _broadcastController = TextEditingController(
      text: widget.defaultBroadcastIp,
    );
  }

  @override
  void dispose() {
    _macController.dispose();
    _broadcastController.dispose();
    _portController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _isSending = true);
    final port = int.tryParse(_portController.text.trim()) ?? 9;
    final ok = await widget.onSend(
      _macController.text,
      _broadcastController.text,
      port,
    );
    if (!mounted) return;
    setState(() => _isSending = false);
    if (ok) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.power_settings_new_rounded, color: AppColors.primary),
          SizedBox(width: 8),
          Expanded(child: Text('Send Wake-on-LAN')),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _macController,
              autofocus: true,
              style: AppTheme.monoStyle(fontSize: 13),
              decoration: const InputDecoration(
                labelText: 'MAC Address',
                hintText: 'AA:BB:CC:DD:EE:FF',
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _broadcastController,
                    style: AppTheme.monoStyle(fontSize: 13),
                    decoration: const InputDecoration(
                      labelText: 'Broadcast IP',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 88,
                  child: TextField(
                    controller: _portController,
                    keyboardType: TextInputType.number,
                    style: AppTheme.monoStyle(fontSize: 13),
                    decoration: const InputDecoration(
                      labelText: 'UDP Port',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSending ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: _isSending ? null : _submit,
          icon: const Icon(Icons.send_rounded, size: 16),
          label: const Text('Send Magic Packet'),
        ),
      ],
    );
  }
}
