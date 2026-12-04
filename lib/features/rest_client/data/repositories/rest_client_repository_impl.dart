import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/rest_client_repository.dart';
import '../datasources/rest_client_local_datasource.dart';
import '../datasources/rest_client_remote_datasource.dart';

@LazySingleton(as: RestClientRepository)
class RestClientRepositoryImpl implements RestClientRepository {
  const RestClientRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
  );

  final RestClientRemoteDataSource _remoteDataSource;
  final RestClientLocalDataSource _localDataSource;

  @override
  FutureEither<HttpResponseEntity> sendRequest(HttpRequestEntity request) async {
    try {
      final response = await _remoteDataSource.sendRequest(request);
      return Right<Failure, HttpResponseEntity>(response);
    } catch (error) {
      return Left<Failure, HttpResponseEntity>(
        FailureMapper.fromException(error),
      );
    }
  }

  @override
  FutureEither<List<HttpRequestEntity>> getSavedRequests() async {
    try {
      final list = await _localDataSource.getSavedRequests();
      return Right<Failure, List<HttpRequestEntity>>(list);
    } catch (error) {
      return Left<Failure, List<HttpRequestEntity>>(
        FailureMapper.fromException(error),
      );
    }
  }

  @override
  FutureEither<void> saveRequest(HttpRequestEntity request) async {
    try {
      await _localDataSource.saveRequest(request);
      return const Right<Failure, void>(null);
    } catch (error) {
      return Left<Failure, void>(FailureMapper.fromException(error));
    }
  }

  @override
  FutureEither<void> deleteSavedRequest(String id) async {
    try {
      await _localDataSource.deleteSavedRequest(id);
      return const Right<Failure, void>(null);
    } catch (error) {
      return Left<Failure, void>(FailureMapper.fromException(error));
    }
  }
}
