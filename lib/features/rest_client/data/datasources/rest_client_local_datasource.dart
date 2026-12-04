import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/security/secure_storage_service.dart';
import '../../../../core/storage/app_database.dart';
import '../../domain/entities/entities.dart';
import '../models/saved_request_mapper.dart';

/// Offline SQLite + SecureStorage datasource for saved REST API requests.
abstract interface class RestClientLocalDataSource {
  Future<List<HttpRequestEntity>> getSavedRequests();
  Future<void> saveRequest(HttpRequestEntity request);
  Future<void> deleteSavedRequest(String id);
}

@LazySingleton(as: RestClientLocalDataSource)
class DriftRestClientLocalDataSource implements RestClientLocalDataSource {
  const DriftRestClientLocalDataSource(this._database, this._secureStorage);

  final AppDatabase _database;
  final SecureStorageService _secureStorage;

  static String _secretKeyFor(String id) => 'rest_client_auth_$id';

  @override
  Future<List<HttpRequestEntity>> getSavedRequests() async {
    try {
      final rows = await (_database.select(_database.savedApiRequests)
            ..orderBy([
              (t) => OrderingTerm(
                expression: t.updatedAt,
                mode: OrderingMode.desc,
              ),
            ]))
          .get();

      final entities = <HttpRequestEntity>[];
      for (final row in rows) {
        AuthConfig auth = const NoAuth();
        final secretRef = row.secretKeyRef;
        if (secretRef != null && row.authType != 'none') {
          final secretEither = await _secureStorage.read(key: secretRef);
          final secretJson = secretEither.fold((_) => null, (value) => value);
          auth = SavedRequestMapper.decodeSecretPayload(
            row.authType,
            secretJson,
          );
        }
        entities.add(SavedRequestMapper.toEntity(row, auth: auth));
      }
      return entities;
    } catch (error, stackTrace) {
      throw StorageException(
        'Failed to load saved API requests: $error',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> saveRequest(HttpRequestEntity request) async {
    try {
      final secretKey = _secretKeyFor(request.id);
      final secretPayload = SavedRequestMapper.encodeSecretPayload(request.auth);

      if (secretPayload != null) {
        final writeResult = await _secureStorage.write(
          key: secretKey,
          value: secretPayload,
        );
        writeResult.match(
          (failure) => throw StorageException(failure.message),
          (_) {},
        );
      } else {
        await _secureStorage.delete(key: secretKey);
      }

      final companion = SavedRequestMapper.toCompanion(
        request,
        secretKeyRef: secretPayload != null ? secretKey : null,
      );

      await _database
          .into(_database.savedApiRequests)
          .insertOnConflictUpdate(companion);
    } catch (error, stackTrace) {
      if (error is StorageException) rethrow;
      throw StorageException(
        'Failed to save API request: $error',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> deleteSavedRequest(String id) async {
    try {
      await _secureStorage.delete(key: _secretKeyFor(id));
      await (_database.delete(
        _database.savedApiRequests,
      )..where((t) => t.id.equals(id))).go();
    } catch (error, stackTrace) {
      throw StorageException(
        'Failed to delete API request: $error',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }
}
