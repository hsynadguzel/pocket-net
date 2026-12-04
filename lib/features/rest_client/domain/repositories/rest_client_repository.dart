import '../../../../core/error/failures.dart';
import '../entities/entities.dart';

/// Contract for executing HTTP/HTTPS requests and persisting API collections.
abstract interface class RestClientRepository {
  /// Sends an HTTP/HTTPS request and returns the response with timings.
  FutureEither<HttpResponseEntity> sendRequest(HttpRequestEntity request);

  /// Loads all saved API requests from offline storage (with secrets resolved).
  FutureEither<List<HttpRequestEntity>> getSavedRequests();

  /// Saves or updates an API request in offline storage (secrets encrypted).
  FutureEither<void> saveRequest(HttpRequestEntity request);

  /// Deletes a saved API request and any associated secret credentials.
  FutureEither<void> deleteSavedRequest(String id);
}
