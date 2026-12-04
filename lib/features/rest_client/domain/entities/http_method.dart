/// Supported HTTP methods for the PocketNet REST API client.
enum HttpMethod {
  get('GET'),
  post('POST'),
  put('PUT'),
  patch('PATCH'),
  delete('DELETE');

  const HttpMethod(this.label);

  final String label;

  static HttpMethod fromString(String raw) {
    final normalized = raw.trim().toUpperCase();
    return HttpMethod.values.firstWhere(
      (method) => method.label == normalized,
      orElse: () => HttpMethod.get,
    );
  }
}
