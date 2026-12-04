import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

/// Modal sheet for pasting or auto-loading a raw cURL command from clipboard.
class CurlImportSheet extends StatefulWidget {
  const CurlImportSheet({
    super.key,
    required this.onImport,
  });

  final bool Function(String rawCurl) onImport;

  @override
  State<CurlImportSheet> createState() => _CurlImportSheetState();
}

class _CurlImportSheetState extends State<CurlImportSheet> {
  final TextEditingController _controller = TextEditingController();
  bool _checkedClipboard = false;

  @override
  void initState() {
    super.initState();
    _loadClipboardIfCurl();
  }

  Future<void> _loadClipboardIfCurl({bool forcePaste = false}) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (!mounted) return;
    if (text.isNotEmpty &&
        (forcePaste || text.toLowerCase().startsWith('curl'))) {
      _controller.text = text;
    }
    setState(() => _checkedClipboard = true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.terminal_rounded, color: AppColors.primary),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Import cURL Command',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              TextButton.icon(
                onPressed: () => _loadClipboardIfCurl(forcePaste: true),
                icon: const Icon(Icons.content_paste_rounded, size: 16),
                label: const Text('Paste'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _controller,
            maxLines: 7,
            minLines: 4,
            style: AppTheme.monoStyle(fontSize: 12, height: 1.4),
            decoration: InputDecoration(
              hintText: _checkedClipboard
                  ? "curl -X POST https://api.example.com/v1/items \\\n  -H 'Authorization: Bearer token' \\\n  -d '{\"name\":\"pocketnet\"}'"
                  : 'Checking clipboard...',
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () {
              final ok = widget.onImport(_controller.text);
              if (ok && mounted) {
                Navigator.of(context).pop();
              }
            },
            icon: const Icon(Icons.download_done_rounded),
            label: const Text('Parse & Populate Request'),
          ),
        ],
      ),
    );
  }
}
