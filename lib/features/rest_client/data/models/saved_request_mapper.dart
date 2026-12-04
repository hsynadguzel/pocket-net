import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../../core/storage/app_database.dart';
import '../../domain/entities/entities.dart';

/// Maps between Drift [SavedApiRequest] rows and domain [HttpRequestEntity].
abstract final class SavedRequestMapper {
  static String encodePairs(List<KeyValuePair> pairs) {
    final list = pairs
        .map(
          (p) => <String, dynamic>{
            'id': p.id,
            'key': p.key,
            'value': p.value,
            'isEnabled': p.isEnabled,
          },
        )
        .toList(growable: false);
    return jsonEncode(list);
  }

  static List<KeyValuePair> decodePairs(String rawJson) {
    if (rawJson.trim().isEmpty || rawJson.trim() == '{}') {
      return const [];
    }
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(
              (item) => KeyValuePair(
                id: item['id']?.toString() ?? '',
                key: item['key']?.toString() ?? '',
                value: item['value']?.toString() ?? '',
                isEnabled: item['isEnabled'] as bool? ?? true,
              ),
            )
            .toList(growable: false);
      }
    } catch (_) {
      return const [];
    }
    return const [];
  }

  static String? encodeSecretPayload(AuthConfig auth) {
    return switch (auth) {
      NoAuth() => null,
      BearerAuth(:final token) => jsonEncode(<String, String>{
        'type': 'bearer',
        'token': token,
      }),
      BasicAuth(:final username, :final password) => jsonEncode(<String, String>{
        'type': 'basic',
        'username': username,
        'password': password,
      }),
    };
  }

  static AuthConfig decodeSecretPayload(String authType, String? secretJson) {
    if (authType == 'none' || secretJson == null || secretJson.isEmpty) {
      return const NoAuth();
    }
    try {
      final decoded = jsonDecode(secretJson);
      if (decoded is Map<String, dynamic>) {
        if (authType == 'bearer') {
          return BearerAuth(token: decoded['token']?.toString() ?? '');
        }
        if (authType == 'basic') {
          return BasicAuth(
            username: decoded['username']?.toString() ?? '',
            password: decoded['password']?.toString() ?? '',
          );
        }
      }
    } catch (_) {
      return const NoAuth();
    }
    return const NoAuth();
  }

  static SavedApiRequestsCompanion toCompanion(
    HttpRequestEntity entity, {
    required String? secretKeyRef,
  }) {
    final now = DateTime.now();
    return SavedApiRequestsCompanion.insert(
      id: entity.id,
      name: entity.name,
      collectionName: Value(entity.collectionName),
      method: entity.method.label,
      url: entity.url,
      queryParamsJson: Value(encodePairs(entity.queryParams)),
      headersJson: Value(encodePairs(entity.headers)),
      authType: Value(entity.auth.typeKey),
      secretKeyRef: Value(secretKeyRef),
      bodyType: Value(entity.bodyType.storageKey),
      bodyContent: Value(entity.bodyContent),
      formFieldsJson: Value(encodePairs(entity.formFields)),
      createdAt: entity.createdAt ?? now,
      updatedAt: entity.updatedAt ?? now,
    );
  }

  static HttpRequestEntity toEntity(
    SavedApiRequest row, {
    required AuthConfig auth,
  }) {
    return HttpRequestEntity(
      id: row.id,
      name: row.name,
      collectionName: row.collectionName,
      method: HttpMethod.fromString(row.method),
      url: row.url,
      queryParams: decodePairs(row.queryParamsJson),
      headers: decodePairs(row.headersJson),
      auth: auth,
      bodyType: BodyType.fromStorageKey(row.bodyType),
      bodyContent: row.bodyContent ?? '',
      formFields: decodePairs(row.formFieldsJson),
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
