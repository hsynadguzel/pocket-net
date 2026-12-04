import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/dns_record.dart';
import '../../domain/usecases/lookup_dns_records_usecase.dart';
import '../providers/ssl_dns_providers.dart';
import '../providers/ssl_dns_state.dart';
import '../widgets/certificate_info_card.dart';
import '../widgets/dns_records_list.dart';

/// Main page for inspecting X.509 SSL certificates and DNS-over-HTTPS records.
class SslDnsInspectorPage extends ConsumerStatefulWidget {
  const SslDnsInspectorPage({super.key});

  @override
  ConsumerState<SslDnsInspectorPage> createState() =>
      _SslDnsInspectorPageState();
}

class _SslDnsInspectorPageState extends ConsumerState<SslDnsInspectorPage> {
  final _domainController = TextEditingController();
  final _portController = TextEditingController(text: '443');

  @override
  void dispose() {
    _domainController.dispose();
    _portController.dispose();
    super.dispose();
  }

  void _runInspect() {
    final domain = _domainController.text.trim();
    final port = int.tryParse(_portController.text.trim()) ?? 443;
    FocusScope.of(context).unfocus();
    ref.read(sslDnsInspectorProvider.notifier).inspectAll(
      domain: domain,
      port: port,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(sslDnsInspectorProvider);
    final notifier = ref.read(sslDnsInspectorProvider.notifier);
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;

    return DefaultTabController(
      length: 2,
      child: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _domainController,
                              style: AppTheme.monoStyle(fontSize: 13),
                              keyboardType: TextInputType.url,
                              textInputAction: TextInputAction.search,
                              onSubmitted: (_) => _runInspect(),
                              decoration: InputDecoration(
                                labelText: 'Domain / Hostname',
                                hintText: 'api.github.com',
                                prefixIcon: const Icon(
                                  Icons.language_rounded,
                                  size: 18,
                                ),
                                suffixIcon: _domainController.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.close, size: 16),
                                        onPressed: () {
                                          _domainController.clear();
                                          setState(() {});
                                        },
                                      )
                                    : null,
                              ),
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 82,
                            child: TextField(
                              controller: _portController,
                              style: AppTheme.monoStyle(fontSize: 13),
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Port',
                                hintText: '443',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<DohProvider>(
                              initialValue: state.provider,
                              isExpanded: true,
                              isDense: true,
                              decoration: const InputDecoration(
                                labelText: 'DoH Resolver',
                                prefixIcon: Icon(Icons.dns_rounded, size: 18),
                              ),
                              items: [
                                for (final p in DohProvider.values)
                                  DropdownMenuItem(
                                    value: p,
                                    child: Text(
                                      p.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                              ],
                              onChanged: (value) {
                                if (value != null) notifier.setProvider(value);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton.icon(
                            onPressed: state.isBusy ? null : _runInspect,
                            icon: state.isBusy
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.search_rounded, size: 18),
                            label: Text(state.isBusy ? 'Inspecting' : 'Inspect'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            Text(
                              'DNS:',
                              style: AppTheme.monoStyle(
                                fontSize: 11,
                                color: secondary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            for (final type
                                in LookupDnsRecordsUseCase.supportedTypes)
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: FilterChip(
                                  label: Text(
                                    type,
                                    style: AppTheme.monoStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  selected: state.selectedRecordTypes.contains(
                                    type,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                  onSelected: (_) =>
                                      notifier.toggleRecordType(type),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: TabBar(
              tabs: [
                Tab(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.verified_user_outlined, size: 16),
                      const SizedBox(width: 6),
                      const Flexible(
                        child: Text(
                          'SSL Certificate',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (state.certInfo != null) ...[
                        const SizedBox(width: 6),
                        Icon(
                          Icons.circle,
                          size: 8,
                          color: state.certInfo!.isExpired
                              ? AppColors.error
                              : (state.certInfo!.isExpiringSoon()
                                    ? AppColors.warning
                                    : AppColors.success),
                        ),
                      ],
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.dns_outlined, size: 16),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          state.hasQueriedDns
                              ? 'DNS (${state.dnsRecords.length})'
                              : 'DNS Records',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        body: TabBarView(
          children: [
            _SslTabBody(state: state),
            _DnsTabBody(state: state),
          ],
        ),
      ),
    );
  }
}

class _SslTabBody extends StatelessWidget {
  const _SslTabBody({required this.state});

  final SslDnsState state;

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;

    if (state.isInspectingCert) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        if (state.certFailure != null) ...[
          _InspectorFailureCard(failure: state.certFailure!),
          const SizedBox(height: 10),
        ],
        if (state.certInfo != null)
          CertificateInfoCard(certificate: state.certInfo!)
        else if (state.certFailure == null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    size: 36,
                    color: secondary,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Enter a domain (e.g. api.github.com) and tap Inspect to examine its TLS X.509 certificate.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: secondary, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _DnsTabBody extends StatelessWidget {
  const _DnsTabBody({required this.state});

  final SslDnsState state;

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;

    if (state.isLookingUpDns) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        if (state.dnsFailure != null) ...[
          _InspectorFailureCard(failure: state.dnsFailure!),
          const SizedBox(height: 10),
        ],
        if (state.hasQueriedDns && state.dnsFailure == null)
          DnsRecordsList(
            records: state.dnsRecords,
            provider: state.provider,
          )
        else if (!state.hasQueriedDns && state.dnsFailure == null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(Icons.dns_outlined, size: 36, color: secondary),
                  const SizedBox(height: 10),
                  Text(
                    'Query A, AAAA, CNAME, MX, NS, and TXT records directly over HTTPS via Cloudflare or Google DoH.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: secondary, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _InspectorFailureCard extends StatelessWidget {
  const _InspectorFailureCard({required this.failure});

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
