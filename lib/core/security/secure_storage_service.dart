import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../error/failures.dart';

/// Abstraction over encrypted key-value storage for sensitive credentials
/// such as API keys, Bearer tokens, and Basic Auth secrets.
abstract interface class SecureStorageService {
  FutureEither<void> write({required String key, required String value});
  FutureEither<String?> read({required String key});
  FutureEither<void> delete({required String key});
  FutureEither<void> deleteAll();
  FutureEither<bool> containsKey({required String key});
}

/// Default [SecureStorageService] backed by [FlutterSecureStorage].
@LazySingleton(as: SecureStorageService)
class FlutterSecureStorageService implements SecureStorageService {
  const FlutterSecureStorageService(this._storage);

  final FlutterSecureStorage _storage;

  @override
  FutureEither<void> write({required String key, required String value}) async {
    try {
      await _storage.write(key: key, value: value);
      return const Right<Failure, void>(null);
    } catch (error) {
      return Left<Failure, void>(
        StorageFailure('Failed to write secure value for "$key": $error'),
      );
    }
  }

  @override
  FutureEither<String?> read({required String key}) async {
    try {
      final value = await _storage.read(key: key);
      return Right<Failure, String?>(value);
    } catch (error) {
      return Left<Failure, String?>(
        StorageFailure('Failed to read secure value for "$key": $error'),
      );
    }
  }

  @override
  FutureEither<void> delete({required String key}) async {
    try {
      await _storage.delete(key: key);
      return const Right<Failure, void>(null);
    } catch (error) {
      return Left<Failure, void>(
        StorageFailure('Failed to delete secure value for "$key": $error'),
      );
    }
  }

  @override
  FutureEither<void> deleteAll() async {
    try {
      await _storage.deleteAll();
      return const Right<Failure, void>(null);
    } catch (error) {
      return Left<Failure, void>(
        StorageFailure('Failed to clear secure storage: $error'),
      );
    }
  }

  @override
  FutureEither<bool> containsKey({required String key}) async {
    try {
      final exists = await _storage.containsKey(key: key);
      return Right<Failure, bool>(exists);
    } catch (error) {
      return Left<Failure, bool>(
        StorageFailure('Failed to check secure key "$key": $error'),
      );
    }
  }
}
