import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../entities/entities.dart';
import '../repositories/rest_client_repository.dart';

/// Retrieves all saved API requests from offline storage.
@injectable
class GetSavedApiRequestsUseCase {
  const GetSavedApiRequestsUseCase(this._repository);

  final RestClientRepository _repository;

  FutureEither<List<HttpRequestEntity>> call() {
    return _repository.getSavedRequests();
  }
}
