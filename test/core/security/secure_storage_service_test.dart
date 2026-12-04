import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:lanlens/core/error/failures.dart';
import 'package:lanlens/core/security/secure_storage_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockFlutterSecureStorage extends Mock
    implements FlutterSecureStorage {}

void main() {
  late _MockFlutterSecureStorage mockStorage;
  late FlutterSecureStorageService service;

  setUp(() {
    mockStorage = _MockFlutterSecureStorage();
    service = FlutterSecureStorageService(mockStorage);
  });

  group('FlutterSecureStorageService', () {
    test('write returns Right on success and Left(StorageFailure) on error', () async {
      when(
        () => mockStorage.write(key: 'api_token', value: 'secret'),
      ).thenAnswer((_) async {});

      final ok = await service.write(key: 'api_token', value: 'secret');
      expect(ok, const Right<Failure, void>(null));

      when(
        () => mockStorage.write(key: 'api_token', value: 'secret'),
      ).thenThrow(Exception('keystore locked'));

      final err = await service.write(key: 'api_token', value: 'secret');
      expect(err.isLeft(), isTrue);
      err.match(
        (failure) => expect(failure, isA<StorageFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('read returns stored string when present', () async {
      when(() => mockStorage.read(key: 'api_token')).thenAnswer(
        (_) async => 'bearer_123',
      );

      final result = await service.read(key: 'api_token');
      expect(result, const Right<Failure, String?>('bearer_123'));
    });

    test('containsKey and delete delegate cleanly', () async {
      when(() => mockStorage.containsKey(key: 'k1')).thenAnswer(
        (_) async => true,
      );
      when(() => mockStorage.delete(key: 'k1')).thenAnswer((_) async {});

      expect(
        await service.containsKey(key: 'k1'),
        const Right<Failure, bool>(true),
      );
      expect(
        await service.delete(key: 'k1'),
        const Right<Failure, void>(null),
      );
    });
  });
}
