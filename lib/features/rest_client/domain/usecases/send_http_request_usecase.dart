import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../entities/entities.dart';
import '../repositories/rest_client_repository.dart';

/// Validates and dispatches an [HttpRequestEntity] via [RestClientRepository].
@injectable
class SendHttpRequestUseCase {
  const SendHttpRequestUseCase(this._repository);

  final RestClientRepository _repository;

  FutureEither<HttpResponseEntity> call(HttpRequestEntity request) async {
    final trimmedUrl = request.url.trim();
    if (trimmedUrl.isEmpty) {
      return const Left<Failure, HttpResponseEntity>(
        ValidationFailure(
          'Request URL cannot be empty',
          field: 'url',
          code: 'EMPTY_URL',
        ),
      );
    }

    final normalizedUrl = _normalizeUrl(trimmedUrl);
    final uri = Uri.tryParse(normalizedUrl);
    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return Left<Failure, HttpResponseEntity>(
        ValidationFailure(
          'Enter a valid HTTP or HTTPS URL (e.g. https://api.example.com)',
          field: 'url',
          code: 'INVALID_URL',
        ),
      );
    }

    if (request.bodyType == BodyType.rawJson &&
        request.bodyContent.trim().isNotEmpty) {
      try {
        jsonDecode(request.bodyContent);
      } on FormatException catch (e) {
        return Left<Failure, HttpResponseEntity>(
          ValidationFailure(
            'Invalid JSON body: ${e.message}',
            field: 'body',
            code: 'INVALID_JSON',
          ),
        );
      }
    }

    return _repository.sendRequest(request.copyWith(url: normalizedUrl));
  }

  static String _normalizeUrl(String raw) {
    if (raw.contains('://')) {
      return raw;
    }
    return 'https://$raw';
  }
}
