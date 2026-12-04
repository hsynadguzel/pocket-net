import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:lanlens/core/error/failures.dart';
import 'package:lanlens/core/security/secure_storage_service.dart';
import 'package:lanlens/core/storage/app_database.dart';
import 'package:lanlens/features/rest_client/data/datasources/rest_client_local_datasource.dart';
import 'package:lanlens/features/rest_client/domain/entities/entities.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecureStorageService extends Mock implements SecureStorageService {}

void main() {
  late AppDatabase database;
  late _MockSecureStorageService secureStorage;
  late DriftRestClientLocalDataSource dataSource;
  final inMemorySecrets = <String, String>{};

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    secureStorage = _MockSecureStorageService();
    inMemorySecrets.clear();

    when(
      () => secureStorage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((invocation) async {
      final key = invocation.namedArguments[#key] as String;
      final value = invocation.namedArguments[#value] as String;
      inMemorySecrets[key] = value;
      return const Right<Failure, void>(null);
    });

    when(
      () => secureStorage.read(key: any(named: 'key')),
    ).thenAnswer((invocation) async {
      final key = invocation.namedArguments[#key] as String;
      return Right<Failure, String?>(inMemorySecrets[key]);
    });

    when(
      () => secureStorage.delete(key: any(named: 'key')),
    ).thenAnswer((invocation) async {
      final key = invocation.namedArguments[#key] as String;
      inMemorySecrets.remove(key);
      return const Right<Failure, void>(null);
    });

    dataSource = DriftRestClientLocalDataSource(database, secureStorage);
  });

  tearDown(() async {
    await database.close();
  });

  group('DriftRestClientLocalDataSource', () {
    test('persists request in Drift while keeping Bearer token in SecureStorage', () async {
      const request = HttpRequestEntity(
        id: 'req-42',
        name: 'Auth Endpoint',
        method: HttpMethod.post,
        url: 'https://api.example.com/auth',
        queryParams: [KeyValuePair(id: 'q1', key: 'v', value: '2')],
        headers: [KeyValuePair(id: 'h1', key: 'X-Trace', value: 'abc')],
        auth: BearerAuth(token: 'super_secret_jwt'),
        bodyType: BodyType.rawJson,
        bodyContent: '{"grant":"token"}',
      );

      await dataSource.saveRequest(request);

      expect(inMemorySecrets.containsKey('rest_client_auth_req-42'), isTrue);
      expect(
        inMemorySecrets['rest_client_auth_req-42'],
        contains('super_secret_jwt'),
      );

      final loaded = await dataSource.getSavedRequests();
      expect(loaded.length, 1);
      expect(loaded.first.id, 'req-42');
      expect(loaded.first.method, HttpMethod.post);
      expect(loaded.first.auth, const BearerAuth(token: 'super_secret_jwt'));
      expect(loaded.first.queryParams.first.key, 'v');
      expect(loaded.first.bodyContent, '{"grant":"token"}');

      await dataSource.deleteSavedRequest('req-42');
      expect(inMemorySecrets.containsKey('rest_client_auth_req-42'), isFalse);
      expect(await dataSource.getSavedRequests(), isEmpty);
    });
  });
}
