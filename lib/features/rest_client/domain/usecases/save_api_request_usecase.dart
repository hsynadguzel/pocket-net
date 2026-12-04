import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../entities/entities.dart';
import '../repositories/rest_client_repository.dart';

/// Persists an API request preset into offline Drift storage + SecureStorage.
@injectable
class SaveApiRequestUseCase {
  const SaveApiRequestUseCase(this._repository);

  final RestClientRepository _repository;

  FutureEither<void> call(HttpRequestEntity request) async {
    if (request.url.trim().isEmpty) {
      return const Left<Failure, void>(
        ValidationFailure(
          'Cannot save a request without a URL',
          field: 'url',
          code: 'EMPTY_URL',
        ),
      );
    }

    final now = DateTime.now();
    final normalized = request.copyWith(
      name: request.name.trim().isEmpty ? request.url.trim() : request.name.trim(),
      createdAt: request.createdAt ?? now,
      updatedAt: now,
    );

    return _repository.saveRequest(normalized);
  }
}
