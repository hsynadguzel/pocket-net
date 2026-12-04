/// Key-value entry used for query parameters, HTTP headers, and form fields.
class KeyValuePair {
  const KeyValuePair({
    required this.id,
    this.key = '',
    this.value = '',
    this.isEnabled = true,
  });

  final String id;
  final String key;
  final String value;
  final bool isEnabled;

  bool get isActive => isEnabled && key.trim().isNotEmpty;

  KeyValuePair copyWith({
    String? id,
    String? key,
    String? value,
    bool? isEnabled,
  }) {
    return KeyValuePair(
      id: id ?? this.id,
      key: key ?? this.key,
      value: value ?? this.value,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is KeyValuePair &&
        other.id == id &&
        other.key == key &&
        other.value == value &&
        other.isEnabled == isEnabled;
  }

  @override
  int get hashCode => Object.hash(id, key, value, isEnabled);
}
