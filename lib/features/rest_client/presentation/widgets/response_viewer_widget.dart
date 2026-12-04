import 'package:flutter/services.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_highlight/themes/atom-one-dark.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/http_response_entity.dart';
import '../../domain/entities/request_timings.dart';
import 'http_method_badge.dart';

/// Displays HTTP response metadata, syntax-highlighted JSON body, headers, and timings.
class ResponseViewerWidget extends StatelessWidget {
  const ResponseViewerWidget({
    super.key,
    required this.response,
  });

  final HttpResponseEntity response;

  @override
  Widget build(BuildContext context) {
    final statusColor = colorForStatusCode(response.statusCode);
    final borderColor = Theme.of(context).colorScheme.outline;

    return DefaultTabController(
      length: 3,
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _MetricPill(
                        label:
                            '${response.statusCode} ${response.statusMessage}'.trim(),
                        color: statusColor,
                      ),
                      _MetricPill(
                        label: '${response.timings.totalMs} ms',
                        color: AppColors.info,
                      ),
                      _MetricPill(
                        label: _formatBytes(response.bodyBytesLength),
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                  IconButton(
                    tooltip: 'Copy response body',
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(text: response.prettyBody),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Response body copied to clipboard'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            Divider(color: borderColor, height: 1),
            TabBar(
              tabs: [
                const Tab(text: 'Body'),
                Tab(text: 'Headers (${response.headers.length})'),
                const Tab(text: 'Timings'),
              ],
            ),
            SizedBox(
              height: 300,
              child: TabBarView(
                children: [
                  _BodyTab(response: response),
                  _HeadersTab(headers: response.headers),
                  _TimingsTab(timings: response.timings),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: AppTheme.monoStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _BodyTab extends StatelessWidget {
  const _BodyTab({required this.response});

  final HttpResponseEntity response;

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;
    if (response.prettyBody.isEmpty) {
      return Center(
        child: Text(
          '(Empty response body)',
          style: AppTheme.monoStyle(fontSize: 12.5, color: secondary),
        ),
      );
    }

    final customTheme = Map<String, TextStyle>.from(atomOneDarkTheme)
      ..['root'] = TextStyle(
        backgroundColor: Theme.of(context).colorScheme.surface,
        color: Theme.of(context).colorScheme.onSurface,
      );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: response.isJson
          ? HighlightView(
              response.prettyBody,
              language: 'json',
              theme: customTheme,
              padding: EdgeInsets.zero,
              textStyle: AppTheme.monoStyle(fontSize: 12.5, height: 1.45),
            )
          : SelectableText(
              response.prettyBody,
              style: AppTheme.monoStyle(fontSize: 12.5, height: 1.45),
            ),
    );
  }
}

class _HeadersTab extends StatelessWidget {
  const _HeadersTab({required this.headers});

  final Map<String, List<String>> headers;

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;
    if (headers.isEmpty) {
      return Center(
        child: Text(
          'No response headers',
          style: TextStyle(color: secondary, fontSize: 13),
        ),
      );
    }

    final entries = headers.entries.toList(growable: false);
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const Divider(height: 12),
      itemBuilder: (context, index) {
        final entry = entries[index];
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: SelectableText(
                entry.key,
                style: AppTheme.monoStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: SelectableText(
                entry.value.join(', '),
                style: AppTheme.monoStyle(fontSize: 12),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TimingsTab extends StatelessWidget {
  const _TimingsTab({required this.timings});

  final RequestTimings timings;

  @override
  Widget build(BuildContext context) {
    final total = timings.totalMs <= 0 ? 1 : timings.totalMs;

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _TimingRow(
          label: 'DNS Lookup',
          ms: timings.dnsLookupMs,
          totalMs: total,
          color: AppColors.info,
        ),
        const SizedBox(height: 10),
        _TimingRow(
          label: 'TCP Handshake',
          ms: timings.tcpHandshakeMs,
          totalMs: total,
          color: AppColors.methodPatch,
        ),
        const SizedBox(height: 10),
        _TimingRow(
          label: 'Waiting (TTFB)',
          ms: timings.ttfbMs,
          totalMs: total,
          color: AppColors.warning,
        ),
        const SizedBox(height: 10),
        _TimingRow(
          label: 'Content Download',
          ms: timings.contentDownloadMs,
          totalMs: total,
          color: AppColors.success,
        ),
        const Divider(height: 22),
        _TimingRow(
          label: 'Total Duration',
          ms: timings.totalMs,
          totalMs: total,
          color: AppColors.primary,
          isTotal: true,
        ),
      ],
    );
  }
}

class _TimingRow extends StatelessWidget {
  const _TimingRow({
    required this.label,
    required this.ms,
    required this.totalMs,
    required this.color,
    this.isTotal = false,
  });

  final String label;
  final int? ms;
  final int totalMs;
  final Color color;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    final valueText = ms != null ? '$ms ms' : 'N/A';
    final fraction = ms != null ? (ms! / totalMs).clamp(0.0, 1.0) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            Text(
              valueText,
              style: AppTheme.monoStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: ms != null
                    ? color
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 6,
            backgroundColor: Theme.of(
              context,
            ).colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
