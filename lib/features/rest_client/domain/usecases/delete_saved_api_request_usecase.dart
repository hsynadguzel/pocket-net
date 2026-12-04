import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../repositories/rest_client_repository.dart';

/// Deletes a saved API request and its associated encrypted credentials.
@injectable
class DeleteSavedApiRequestUseCase {
  const DeleteSavedApiRequestUseCase(this._repository);

  final RestClientRepository _repository;

  FutureEither<void> call(String id) {
    return _repository.deleteSavedRequest(id);
  }
}
