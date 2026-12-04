import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/entities.dart';
import '../providers/rest_client_providers.dart';
import '../widgets/auth_editor_widget.dart';
import '../widgets/body_editor_widget.dart';
import '../widgets/curl_import_sheet.dart';
import '../widgets/http_method_badge.dart';
import '../widgets/key_value_editor_widget.dart';
import '../widgets/response_viewer_widget.dart';
import '../widgets/saved_requests_sheet.dart';

/// Main workspace page for the REST API Client & cURL Importer module.
class RestClientPage extends ConsumerStatefulWidget {
  const RestClientPage({super.key});

  @override
  ConsumerState<RestClientPage> createState() => _RestClientPageState();
}

class _RestClientPageState extends ConsumerState<RestClientPage> {
  late final TextEditingController _urlController;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(
      text: ref.read(restClientProvider).request.url,
    );
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _openCurlImportSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => CurlImportSheet(
        onImport: (raw) => ref.read(restClientProvider.notifier).importCurl(raw),
      ),
    );
  }

  Future<void> _openSaveDialog() async {
    final currentName = ref.read(restClientProvider).request.name;
    final nameController = TextEditingController(text: currentName);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Save API Request'),
        content: TextField(
          controller: nameController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Request Name',
            hintText: 'e.g. Get User Profile',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await ref
          .read(restClientProvider.notifier)
          .saveCurrentRequest(name: nameController.text);
    }
    nameController.dispose();
  }

  Future<void> _openSavedSheet() async {
    await ref.read(restClientProvider.notifier).loadSavedRequests();
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => Consumer(
        builder: (context, sheetRef, _) {
          final sheetState = sheetRef.watch(restClientProvider);
          return SavedRequestsSheet(
            requests: sheetState.savedRequests,
            isLoading: sheetState.isLoadingSaved,
            onSelect: (req) =>
                sheetRef.read(restClientProvider.notifier).loadRequest(req),
            onDelete: (id) => sheetRef
                .read(restClientProvider.notifier)
                .deleteSavedRequest(id),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(restClientProvider);
    final notifier = ref.read(restClientProvider.notifier);

    ref.listen<String>(
      restClientProvider.select((s) => s.request.url),
      (_, nextUrl) {
        if (_urlController.text != nextUrl) {
          _urlController.text = nextUrl;
        }
      },
    );

    ref.listen<String?>(
      restClientProvider.select((s) => s.noticeMessage),
      (_, notice) {
        if (notice != null && notice.isNotEmpty) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(notice),
                duration: const Duration(seconds: 2),
              ),
            );
          notifier.clearNotice();
        }
      },
    );

    final req = state.request;
    final activeParamsCount = req.queryParams.where((p) => p.isActive).length;
    final activeHeadersCount = req.headers.where((h) => h.isActive).length;

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _UrlRequestBar(
          method: req.method,
          urlController: _urlController,
          isSending: state.isSending,
          onMethodChanged: notifier.setMethod,
          onUrlChanged: notifier.setUrl,
          onSend: notifier.sendRequest,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _openCurlImportSheet,
              icon: const Icon(Icons.terminal_rounded, size: 16),
              label: const Text('Import cURL'),
            ),
            OutlinedButton.icon(
              onPressed: _openSaveDialog,
              icon: const Icon(Icons.bookmark_add_outlined, size: 16),
              label: const Text('Save'),
            ),
            OutlinedButton.icon(
              onPressed: _openSavedSheet,
              icon: const Icon(Icons.folder_open_rounded, size: 16),
              label: const Text('Collections'),
            ),
            TextButton.icon(
              onPressed: notifier.newRequest,
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text('New'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DefaultTabController(
          length: 4,
          child: Card(
            child: Column(
              children: [
                TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  tabs: [
                    Tab(
                      text: activeParamsCount > 0
                          ? 'Params ($activeParamsCount)'
                          : 'Params',
                    ),
                    Tab(
                      text: activeHeadersCount > 0
                          ? 'Headers ($activeHeadersCount)'
                          : 'Headers',
                    ),
                    Tab(
                      text: req.auth is NoAuth ? 'Auth' : 'Auth •',
                    ),
                    Tab(
                      text: req.bodyType == BodyType.none ? 'Body' : 'Body •',
                    ),
                  ],
                ),
                SizedBox(
                  height: 250,
                  child: TabBarView(
                    children: [
                      SingleChildScrollView(
                        padding: const EdgeInsets.all(12),
                        child: KeyValueEditorWidget(
                          pairs: req.queryParams,
                          keyHint: 'param',
                          valueHint: 'value',
                          emptyLabel: 'No query parameters configured.',
                          onAdd: notifier.addQueryParam,
                          onUpdate: notifier.updateQueryParam,
                          onRemove: notifier.removeQueryParam,
                        ),
                      ),
                      SingleChildScrollView(
                        padding: const EdgeInsets.all(12),
                        child: KeyValueEditorWidget(
                          pairs: req.headers,
                          keyHint: 'Header-Name',
                          valueHint: 'value',
                          emptyLabel: 'No custom headers configured.',
                          onAdd: notifier.addHeader,
                          onUpdate: notifier.updateHeader,
                          onRemove: notifier.removeHeader,
                        ),
                      ),
                      SingleChildScrollView(
                        padding: const EdgeInsets.all(12),
                        child: AuthEditorWidget(
                          auth: req.auth,
                          onChanged: notifier.setAuth,
                        ),
                      ),
                      SingleChildScrollView(
                        padding: const EdgeInsets.all(12),
                        child: BodyEditorWidget(
                          bodyType: req.bodyType,
                          bodyContent: req.bodyContent,
                          formFields: req.formFields,
                          onBodyTypeChanged: notifier.setBodyType,
                          onBodyContentChanged: notifier.setBodyContent,
                          onFormatJson: notifier.formatJsonBody,
                          onAddFormField: notifier.addFormField,
                          onUpdateFormField: notifier.updateFormField,
                          onRemoveFormField: notifier.removeFormField,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (state.failure != null) ...[
          const SizedBox(height: 12),
          _FailureBanner(failure: state.failure!),
        ],
        if (state.response != null) ...[
          const SizedBox(height: 12),
          ResponseViewerWidget(response: state.response!),
        ],
      ],
    );
  }
}

class _UrlRequestBar extends StatelessWidget {
  const _UrlRequestBar({
    required this.method,
    required this.urlController,
    required this.isSending,
    required this.onMethodChanged,
    required this.onUrlChanged,
    required this.onSend,
  });

  final HttpMethod method;
  final TextEditingController urlController;
  final bool isSending;
  final ValueChanged<HttpMethod> onMethodChanged;
  final ValueChanged<String> onUrlChanged;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final borderColor = Theme.of(context).colorScheme.outline;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: borderColor),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<HttpMethod>(
                  value: method,
                  isDense: true,
                  items: [
                    for (final m in HttpMethod.values)
                      DropdownMenuItem(
                        value: m,
                        child: Text(
                          m.label,
                          style: AppTheme.monoStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: colorForHttpMethod(m),
                          ),
                        ),
                      ),
                  ],
                  onChanged: (next) {
                    if (next != null) onMethodChanged(next);
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: urlController,
                style: AppTheme.monoStyle(fontSize: 13),
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.send,
                decoration: const InputDecoration(
                  hintText: 'https://api.example.com/v1/status',
                ),
                onChanged: onUrlChanged,
                onSubmitted: (_) => onSend(),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: isSending ? null : onSend,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
              child: isSending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Send'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FailureBanner extends StatelessWidget {
  const _FailureBanner({required this.failure});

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.error,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  failure.code ?? failure.runtimeType.toString(),
                  style: AppTheme.monoStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.error,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  failure.message,
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
