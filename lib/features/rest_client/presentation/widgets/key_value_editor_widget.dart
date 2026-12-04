import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/key_value_pair.dart';

/// Dynamic key-value table editor for query parameters, HTTP headers, and form fields.
class KeyValueEditorWidget extends StatelessWidget {
  const KeyValueEditorWidget({
    super.key,
    required this.pairs,
    required this.keyHint,
    required this.valueHint,
    required this.emptyLabel,
    required this.onAdd,
    required this.onUpdate,
    required this.onRemove,
  });

  final List<KeyValuePair> pairs;
  final String keyHint;
  final String valueHint;
  final String emptyLabel;
  final VoidCallback onAdd;
  final ValueChanged<KeyValuePair> onUpdate;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    final borderColor = Theme.of(context).colorScheme.outline;
    final secondaryColor = Theme.of(context).colorScheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pairs.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              emptyLabel,
              textAlign: TextAlign.center,
              style: TextStyle(color: secondaryColor, fontSize: 13),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: pairs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final pair = pairs[index];
              return _KeyValueRow(
                key: ValueKey(pair.id),
                pair: pair,
                keyHint: keyHint,
                valueHint: valueHint,
                borderColor: borderColor,
                onUpdate: onUpdate,
                onRemove: () => onRemove(pair.id),
              );
            },
          ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Add Row'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            ),
          ),
        ),
      ],
    );
  }
}

class _KeyValueRow extends StatefulWidget {
  const _KeyValueRow({
    super.key,
    required this.pair,
    required this.keyHint,
    required this.valueHint,
    required this.borderColor,
    required this.onUpdate,
    required this.onRemove,
  });

  final KeyValuePair pair;
  final String keyHint;
  final String valueHint;
  final Color borderColor;
  final ValueChanged<KeyValuePair> onUpdate;
  final VoidCallback onRemove;

  @override
  State<_KeyValueRow> createState() => _KeyValueRowState();
}

class _KeyValueRowState extends State<_KeyValueRow> {
  late final TextEditingController _keyController;
  late final TextEditingController _valueController;

  @override
  void initState() {
    super.initState();
    _keyController = TextEditingController(text: widget.pair.key);
    _valueController = TextEditingController(text: widget.pair.value);
  }

  @override
  void didUpdateWidget(covariant _KeyValueRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pair.key != _keyController.text) {
      _keyController.text = widget.pair.key;
    }
    if (widget.pair.value != _valueController.text) {
      _valueController.text = widget.pair.value;
    }
  }

  @override
  void dispose() {
    _keyController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 28,
          height: 28,
          child: Checkbox(
            value: widget.pair.isEnabled,
            onChanged: (checked) {
              widget.onUpdate(
                widget.pair.copyWith(isEnabled: checked ?? true),
              );
            },
            visualDensity: VisualDensity.compact,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: TextField(
            controller: _keyController,
            style: AppTheme.monoStyle(fontSize: 12.5),
            decoration: InputDecoration(hintText: widget.keyHint),
            onChanged: (val) => widget.onUpdate(widget.pair.copyWith(key: val)),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: _valueController,
            style: AppTheme.monoStyle(fontSize: 12.5),
            decoration: InputDecoration(hintText: widget.valueHint),
            onChanged: (val) =>
                widget.onUpdate(widget.pair.copyWith(value: val)),
          ),
        ),
        IconButton(
          onPressed: widget.onRemove,
          icon: const Icon(Icons.close_rounded, size: 18),
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          tooltip: 'Remove row',
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}
