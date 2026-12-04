import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/http_request_entity.dart';
import 'http_method_badge.dart';

/// Modal sheet displaying offline saved API requests from Drift + SecureStorage.
class SavedRequestsSheet extends StatelessWidget {
  const SavedRequestsSheet({
    super.key,
    required this.requests,
    required this.isLoading,
    required this.onSelect,
    required this.onDelete,
  });

  final List<HttpRequestEntity> requests;
  final bool isLoading;
  final ValueChanged<HttpRequestEntity> onSelect;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Saved API Collections',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (requests.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Text(
                  'No saved requests yet. Save any request to access it offline.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: secondary, fontSize: 13),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: requests.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = requests[index];
                    return Card(
                      child: ListTile(
                        dense: true,
                        leading: HttpMethodBadge(method: item.method),
                        title: Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          item.url,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.monoStyle(
                            fontSize: 11.5,
                            color: secondary,
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline_rounded),
                          tooltip: 'Delete saved request',
                          onPressed: () => onDelete(item.id),
                        ),
                        onTap: () {
                          onSelect(item);
                          Navigator.of(context).pop();
                        },
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
