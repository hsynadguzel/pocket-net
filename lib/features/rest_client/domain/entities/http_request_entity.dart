import 'auth_config.dart';
import 'body_type.dart';
import 'http_method.dart';
import 'key_value_pair.dart';

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Pure domain entity representing a configurable HTTP/HTTPS request.
class HttpRequestEntity {
  const HttpRequestEntity({
    required this.id,
    this.name = 'Untitled Request',
    this.collectionName = 'Default',
    this.method = HttpMethod.get,
    this.url = '',
    this.queryParams = const [],
    this.headers = const [],
    this.auth = const NoAuth(),
    this.bodyType = BodyType.none,
    this.bodyContent = '',
    this.formFields = const [],
    this.timeout = const Duration(seconds: 30),
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String collectionName;
  final HttpMethod method;
  final String url;
  final List<KeyValuePair> queryParams;
  final List<KeyValuePair> headers;
  final AuthConfig auth;
  final BodyType bodyType;
  final String bodyContent;
  final List<KeyValuePair> formFields;
  final Duration timeout;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  HttpRequestEntity copyWith({
    String? id,
    String? name,
    String? collectionName,
    HttpMethod? method,
    String? url,
    List<KeyValuePair>? queryParams,
    List<KeyValuePair>? headers,
    AuthConfig? auth,
    BodyType? bodyType,
    String? bodyContent,
    List<KeyValuePair>? formFields,
    Duration? timeout,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return HttpRequestEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      collectionName: collectionName ?? this.collectionName,
      method: method ?? this.method,
      url: url ?? this.url,
      queryParams: queryParams ?? this.queryParams,
      headers: headers ?? this.headers,
      auth: auth ?? this.auth,
      bodyType: bodyType ?? this.bodyType,
      bodyContent: bodyContent ?? this.bodyContent,
      formFields: formFields ?? this.formFields,
      timeout: timeout ?? this.timeout,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HttpRequestEntity &&
        other.id == id &&
        other.name == name &&
        other.collectionName == collectionName &&
        other.method == method &&
        other.url == url &&
        _listEquals(other.queryParams, queryParams) &&
        _listEquals(other.headers, headers) &&
        other.auth == auth &&
        other.bodyType == bodyType &&
        other.bodyContent == bodyContent &&
        _listEquals(other.formFields, formFields) &&
        other.timeout == timeout &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    collectionName,
    method,
    url,
    Object.hashAll(queryParams),
    Object.hashAll(headers),
    auth,
    bodyType,
    bodyContent,
    Object.hashAll(formFields),
    timeout,
    createdAt,
    updatedAt,
  );
}
