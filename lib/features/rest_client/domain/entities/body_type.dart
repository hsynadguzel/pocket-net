/// Supported HTTP request body payload types.
enum BodyType {
  none('None', 'none'),
  rawJson('JSON', 'raw_json'),
  rawText('Raw Text', 'raw_text'),
  formData('Form-Data', 'form_data'),
  xWwwFormUrlEncoded('URL Encoded', 'x_www_form_urlencoded');

  const BodyType(this.label, this.storageKey);

  final String label;
  final String storageKey;

  static BodyType fromStorageKey(String? key) {
    return BodyType.values.firstWhere(
      (type) => type.storageKey == key,
      orElse: () => BodyType.none,
    );
  }
}
