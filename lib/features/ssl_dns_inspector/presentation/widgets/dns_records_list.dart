import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/dns_record.dart';

/// Displays resolved DNS records grouped by RRTYPE with TTL and copy actions.
class DnsRecordsList extends StatelessWidget {
  const DnsRecordsList({
    super.key,
    required this.records,
    required this.provider,
  });

  final List<DnsRecord> records;
  final DohProvider provider;

  static const _typeOrder = ['A', 'AAAA', 'CNAME', 'MX', 'NS', 'TXT'];

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;

    if (records.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(Icons.dns_outlined, size: 36, color: secondary),
              const SizedBox(height: 10),
              Text(
                'No DNS records returned by ${provider.label} for the selected types.',
                textAlign: TextAlign.center,
                style: TextStyle(color: secondary, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    final grouped = <String, List<DnsRecord>>{};
    for (final record in records) {
      grouped.putIfAbsent(record.recordType, () => []).add(record);
    }

    final orderedTypes = [
      for (final type in _typeOrder)
        if (grouped.containsKey(type)) type,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final type in orderedTypes) ...[
          _RecordGroupCard(
            recordType: type,
            records: grouped[type]!,
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _RecordGroupCard extends StatelessWidget {
  const _RecordGroupCard({
    required this.recordType,
    required this.records,
  });

  final String recordType;
  final List<DnsRecord> records;

  Color _typeColor() {
    return switch (recordType) {
      'A' => AppColors.success,
      'AAAA' => AppColors.secondary,
      'CNAME' => AppColors.info,
      'MX' => AppColors.warning,
      'NS' => const Color(0xFFA78BFA),
      'TXT' => const Color(0xFFF472B6),
      _ => AppColors.primary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final badgeColor = _typeColor();
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: badgeColor.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Text(
                    recordType,
                    style: AppTheme.monoStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: badgeColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${records.length} ${records.length == 1 ? 'record' : 'records'}',
                  style: AppTheme.monoStyle(fontSize: 11.5, color: secondary),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < records.length; i++) ...[
              if (i > 0) const Divider(height: 16),
              _RecordRow(record: records[i]),
            ],
          ],
        ),
      ),
    );
  }
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({required this.record});

  final DnsRecord record;

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(
                record.displayValue,
                style: AppTheme.monoStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${record.name}  •  TTL ${record.ttl}s',
                style: AppTheme.monoStyle(fontSize: 11, color: secondary),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Copy value',
          visualDensity: VisualDensity.compact,
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: record.displayValue));
            if (!context.mounted) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text('${record.recordType} value copied'),
                  duration: const Duration(seconds: 2),
                ),
              );
          },
          icon: Icon(Icons.copy_rounded, size: 16, color: secondary),
        ),
      ],
    );
  }
}
