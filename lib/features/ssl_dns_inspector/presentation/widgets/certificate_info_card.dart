import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/ssl_certificate_info.dart';

/// Displays parsed X.509 TLS certificate details with expiry status,
/// subject/issuer distinguished names, fingerprints, and SAN entries.
class CertificateInfoCard extends StatelessWidget {
  const CertificateInfoCard({super.key, required this.certificate});

  final SslCertificateInfo certificate;

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;
    final status = _ExpiryStatus.fromCertificate(certificate);
    final progress = _validityProgress(certificate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: status.color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: status.color.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Icon(status.icon, color: status.color, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            certificate.commonName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${certificate.host}:${certificate.port}',
                            style: AppTheme.monoStyle(
                              fontSize: 12,
                              color: secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: status.color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: status.color.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Text(
                        status.badgeText,
                        style: AppTheme.monoStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: status.color,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 5,
                    color: status.color,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Text(
                      'Issued ${_formatUtc(certificate.validFrom)}',
                      style: AppTheme.monoStyle(fontSize: 11, color: secondary),
                    ),
                    Text(
                      'Expires ${_formatUtc(certificate.validTo)}',
                      style: AppTheme.monoStyle(fontSize: 11, color: secondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DetailRow(
                  label: 'SUBJECT',
                  value: certificate.subject,
                  onCopy: () => _copyValue(context, 'Subject', certificate.subject),
                ),
                const Divider(height: 20),
                _DetailRow(
                  label: 'ISSUER (CA)',
                  value: certificate.issuer,
                  onCopy: () => _copyValue(context, 'Issuer', certificate.issuer),
                ),
                const Divider(height: 20),
                _DetailRow(
                  label: 'SHA-256 FINGERPRINT',
                  value: certificate.fingerprint,
                  onCopy: () => _copyValue(
                    context,
                    'SHA-256 Fingerprint',
                    certificate.fingerprint,
                  ),
                ),
                if (certificate.sha1Fingerprint != null &&
                    certificate.sha1Fingerprint!.isNotEmpty) ...[
                  const Divider(height: 20),
                  _DetailRow(
                    label: 'SHA-1 FINGERPRINT',
                    value: certificate.sha1Fingerprint!,
                    onCopy: () => _copyValue(
                      context,
                      'SHA-1 Fingerprint',
                      certificate.sha1Fingerprint!,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (certificate.sanList.isNotEmpty) ...[
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SUBJECT ALTERNATIVE NAMES (${certificate.sanList.length})',
                    style: AppTheme.monoStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: secondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final san in certificate.sanList)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                          ),
                          child: Text(
                            san,
                            style: AppTheme.monoStyle(fontSize: 11.5),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  static double _validityProgress(SslCertificateInfo cert) {
    final totalSeconds = cert.validTo.difference(cert.validFrom).inSeconds;
    if (totalSeconds <= 0) return 1.0;
    final elapsedSeconds = DateTime.now().difference(cert.validFrom).inSeconds;
    return (elapsedSeconds / totalSeconds).clamp(0.0, 1.0);
  }

  static String _formatUtc(DateTime dt) {
    final utc = dt.toUtc();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${utc.year}-${two(utc.month)}-${two(utc.day)} '
        '${two(utc.hour)}:${two(utc.minute)} UTC';
  }

  Future<void> _copyValue(
    BuildContext context,
    String label,
    String value,
  ) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$label copied to clipboard'),
          duration: const Duration(seconds: 2),
        ),
      );
  }
}

class _ExpiryStatus {
  const _ExpiryStatus({
    required this.color,
    required this.icon,
    required this.badgeText,
  });

  final Color color;
  final IconData icon;
  final String badgeText;

  factory _ExpiryStatus.fromCertificate(SslCertificateInfo cert) {
    if (cert.isExpired) {
      final overdue = (-cert.daysUntilExpiry).abs();
      return _ExpiryStatus(
        color: AppColors.error,
        icon: Icons.gpp_bad_rounded,
        badgeText: 'EXPIRED (${overdue}d ago)',
      );
    }
    if (cert.isNotYetValid) {
      return const _ExpiryStatus(
        color: AppColors.warning,
        icon: Icons.schedule_rounded,
        badgeText: 'NOT YET VALID',
      );
    }
    if (cert.isExpiringSoon(days: 30)) {
      return _ExpiryStatus(
        color: AppColors.warning,
        icon: Icons.warning_amber_rounded,
        badgeText: '${cert.daysUntilExpiry}d LEFT',
      );
    }
    return _ExpiryStatus(
      color: AppColors.success,
      icon: Icons.verified_user_rounded,
      badgeText: 'VALID • ${cert.daysUntilExpiry}d',
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    required this.onCopy,
  });

  final String label;
  final String value;
  final VoidCallback onCopy;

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
              Text(
                label,
                style: AppTheme.monoStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: secondary,
                ),
              ),
              const SizedBox(height: 4),
              SelectableText(
                value,
                style: AppTheme.monoStyle(fontSize: 12.5, height: 1.35),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Copy $label',
          visualDensity: VisualDensity.compact,
          onPressed: onCopy,
          icon: Icon(Icons.copy_rounded, size: 16, color: secondary),
        ),
      ],
    );
  }
}
