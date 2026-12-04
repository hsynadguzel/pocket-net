import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/body_type.dart';
import '../../domain/entities/key_value_pair.dart';
import 'key_value_editor_widget.dart';

/// Editor widget for raw JSON, raw text, Form-Data, and URL-encoded bodies.
class BodyEditorWidget extends StatefulWidget {
  const BodyEditorWidget({
    super.key,
    required this.bodyType,
    required this.bodyContent,
    required this.formFields,
    required this.onBodyTypeChanged,
    required this.onBodyContentChanged,
    required this.onFormatJson,
    required this.onAddFormField,
    required this.onUpdateFormField,
    required this.onRemoveFormField,
  });

  final BodyType bodyType;
  final String bodyContent;
  final List<KeyValuePair> formFields;
  final ValueChanged<BodyType> onBodyTypeChanged;
  final ValueChanged<String> onBodyContentChanged;
  final VoidCallback onFormatJson;
  final VoidCallback onAddFormField;
  final ValueChanged<KeyValuePair> onUpdateFormField;
  final ValueChanged<String> onRemoveFormField;

  @override
  State<BodyEditorWidget> createState() => _BodyEditorWidgetState();
}

class _BodyEditorWidgetState extends State<BodyEditorWidget> {
  late final TextEditingController _bodyController;

  @override
  void initState() {
    super.initState();
    _bodyController = TextEditingController(text: widget.bodyContent);
  }

  @override
  void didUpdateWidget(covariant BodyEditorWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.bodyContent != _bodyController.text) {
      _bodyController.text = widget.bodyContent;
    }
  }

  @override
  void dispose() {
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final type in BodyType.values)
              ChoiceChip(
                label: Text(type.label, style: const TextStyle(fontSize: 12)),
                selected: widget.bodyType == type,
                onSelected: (_) => widget.onBodyTypeChanged(type),
                visualDensity: VisualDensity.compact,
              ),
            if (widget.bodyType == BodyType.rawJson)
              TextButton.icon(
                onPressed: widget.onFormatJson,
                icon: const Icon(Icons.auto_fix_high_rounded, size: 16),
                label: const Text('Prettify'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  visualDensity: VisualDensity.compact,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        switch (widget.bodyType) {
          BodyType.none => Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'This request does not have a body.',
              textAlign: TextAlign.center,
              style: TextStyle(color: secondary, fontSize: 13),
            ),
          ),
          BodyType.rawJson || BodyType.rawText => TextField(
            controller: _bodyController,
            maxLines: 8,
            minLines: 5,
            style: AppTheme.monoStyle(fontSize: 12.5, height: 1.45),
            decoration: InputDecoration(
              hintText: widget.bodyType == BodyType.rawJson
                  ? '{\n  "key": "value"\n}'
                  : 'Enter raw request payload...',
            ),
            onChanged: widget.onBodyContentChanged,
          ),
          BodyType.formData || BodyType.xWwwFormUrlEncoded =>
            KeyValueEditorWidget(
              pairs: widget.formFields,
              keyHint: 'field',
              valueHint: 'value',
              emptyLabel: 'No form fields configured.',
              onAdd: widget.onAddFormField,
              onUpdate: widget.onUpdateFormField,
              onRemove: widget.onRemoveFormField,
            ),
        },
      ],
    );
  }
}
