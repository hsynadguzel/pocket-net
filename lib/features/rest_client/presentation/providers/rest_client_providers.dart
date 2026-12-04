import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/entities.dart';
import '../../domain/usecases/delete_saved_api_request_usecase.dart';
import '../../domain/usecases/get_saved_api_requests_usecase.dart';
import '../../domain/usecases/parse_curl_command_usecase.dart';
import '../../domain/usecases/save_api_request_usecase.dart';
import '../../domain/usecases/send_http_request_usecase.dart';
import 'rest_client_state.dart';

final sendHttpRequestUseCaseProvider = Provider<SendHttpRequestUseCase>(
  (ref) => getIt<SendHttpRequestUseCase>(),
);

final parseCurlCommandUseCaseProvider = Provider<ParseCurlCommandUseCase>(
  (ref) => getIt<ParseCurlCommandUseCase>(),
);

final saveApiRequestUseCaseProvider = Provider<SaveApiRequestUseCase>(
  (ref) => getIt<SaveApiRequestUseCase>(),
);

final getSavedApiRequestsUseCaseProvider = Provider<GetSavedApiRequestsUseCase>(
  (ref) => getIt<GetSavedApiRequestsUseCase>(),
);

final deleteSavedApiRequestUseCaseProvider =
    Provider<DeleteSavedApiRequestUseCase>(
      (ref) => getIt<DeleteSavedApiRequestUseCase>(),
    );

final restClientProvider =
    NotifierProvider<RestClientNotifier, RestClientState>(
      RestClientNotifier.new,
    );

/// Manages active HTTP request editing, execution, cURL import, and saved
/// offline request collections.
class RestClientNotifier extends Notifier<RestClientState> {
  int _idSeed = 0;

  String _nextId(String prefix) =>
      '${prefix}_${DateTime.now().microsecondsSinceEpoch}_${++_idSeed}';

  @override
  RestClientState build() => RestClientState.initial();

  void clearNotice() {
    state = state.copyWith(clearNotice: true);
  }

  void newRequest() {
    state = RestClientState.initial().copyWith(
      savedRequests: state.savedRequests,
    );
  }

  void setMethod(HttpMethod method) {
    state = state.copyWith(
      request: state.request.copyWith(method: method),
      clearFailure: true,
    );
  }

  void setUrl(String url) {
    state = state.copyWith(
      request: state.request.copyWith(url: url),
      clearFailure: true,
    );
  }

  void setAuth(AuthConfig auth) {
    state = state.copyWith(
      request: state.request.copyWith(auth: auth),
    );
  }

  void setBodyType(BodyType bodyType) {
    state = state.copyWith(
      request: state.request.copyWith(bodyType: bodyType),
    );
  }

  void setBodyContent(String content) {
    state = state.copyWith(
      request: state.request.copyWith(bodyContent: content),
    );
  }

  void formatJsonBody() {
    final raw = state.request.bodyContent.trim();
    if (raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      final pretty = const JsonEncoder.withIndent('  ').convert(decoded);
      state = state.copyWith(
        request: state.request.copyWith(bodyContent: pretty),
        clearFailure: true,
      );
    } on FormatException catch (e) {
      state = state.copyWith(
        failure: ValidationFailure(
          'Cannot format invalid JSON: ${e.message}',
          field: 'body',
        ),
      );
    }
  }

  void addQueryParam() {
    final updated = [
      ...state.request.queryParams,
      KeyValuePair(id: _nextId('qry')),
    ];
    state = state.copyWith(
      request: state.request.copyWith(queryParams: updated),
    );
  }

  void updateQueryParam(KeyValuePair updatedPair) {
    final updated = state.request.queryParams
        .map((item) => item.id == updatedPair.id ? updatedPair : item)
        .toList(growable: false);
    state = state.copyWith(
      request: state.request.copyWith(queryParams: updated),
    );
  }

  void removeQueryParam(String id) {
    final updated = state.request.queryParams
        .where((item) => item.id != id)
        .toList(growable: false);
    state = state.copyWith(
      request: state.request.copyWith(queryParams: updated),
    );
  }

  void addHeader() {
    final updated = [
      ...state.request.headers,
      KeyValuePair(id: _nextId('hdr')),
    ];
    state = state.copyWith(
      request: state.request.copyWith(headers: updated),
    );
  }

  void updateHeader(KeyValuePair updatedPair) {
    final updated = state.request.headers
        .map((item) => item.id == updatedPair.id ? updatedPair : item)
        .toList(growable: false);
    state = state.copyWith(
      request: state.request.copyWith(headers: updated),
    );
  }

  void removeHeader(String id) {
    final updated = state.request.headers
        .where((item) => item.id != id)
        .toList(growable: false);
    state = state.copyWith(
      request: state.request.copyWith(headers: updated),
    );
  }

  void addFormField() {
    final updated = [
      ...state.request.formFields,
      KeyValuePair(id: _nextId('frm')),
    ];
    state = state.copyWith(
      request: state.request.copyWith(formFields: updated),
    );
  }

  void updateFormField(KeyValuePair updatedPair) {
    final updated = state.request.formFields
        .map((item) => item.id == updatedPair.id ? updatedPair : item)
        .toList(growable: false);
    state = state.copyWith(
      request: state.request.copyWith(formFields: updated),
    );
  }

  void removeFormField(String id) {
    final updated = state.request.formFields
        .where((item) => item.id != id)
        .toList(growable: false);
    state = state.copyWith(
      request: state.request.copyWith(formFields: updated),
    );
  }

  Future<void> sendRequest() async {
    if (state.isSending) return;
    state = state.copyWith(
      isSending: true,
      clearFailure: true,
      clearNotice: true,
    );

    final useCase = ref.read(sendHttpRequestUseCaseProvider);
    final result = await useCase(state.request);

    result.match(
      (failure) {
        state = state.copyWith(
          isSending: false,
          failure: failure,
        );
      },
      (response) {
        state = state.copyWith(
          isSending: false,
          response: response,
          clearFailure: true,
        );
      },
    );
  }

  bool importCurl(String rawCurl) {
    final parser = ref.read(parseCurlCommandUseCaseProvider);
    final result = parser(rawCurl, requestId: state.request.id);

    return result.match(
      (failure) {
        state = state.copyWith(failure: failure);
        return false;
      },
      (parsedRequest) {
        state = state.copyWith(
          request: parsedRequest,
          clearResponse: true,
          clearFailure: true,
          noticeMessage: 'Imported cURL command (${parsedRequest.method.label})',
        );
        return true;
      },
    );
  }

  Future<void> loadSavedRequests() async {
    state = state.copyWith(isLoadingSaved: true);
    final useCase = ref.read(getSavedApiRequestsUseCaseProvider);
    final result = await useCase();

    result.match(
      (failure) {
        state = state.copyWith(
          isLoadingSaved: false,
          failure: failure,
        );
      },
      (requests) {
        state = state.copyWith(
          isLoadingSaved: false,
          savedRequests: requests,
        );
      },
    );
  }

  Future<bool> saveCurrentRequest({
    required String name,
    String collectionName = 'Default',
  }) async {
    final toSave = state.request.copyWith(
      name: name,
      collectionName: collectionName,
    );
    final useCase = ref.read(saveApiRequestUseCaseProvider);
    final result = await useCase(toSave);

    return result.match(
      (failure) {
        state = state.copyWith(failure: failure);
        return false;
      },
      (_) async {
        state = state.copyWith(
          request: toSave,
          clearFailure: true,
          noticeMessage: 'Saved "$name"',
        );
        await loadSavedRequests();
        return true;
      },
    );
  }

  void loadRequest(HttpRequestEntity request) {
    state = state.copyWith(
      request: request,
      clearResponse: true,
      clearFailure: true,
      noticeMessage: 'Loaded "${request.name}"',
    );
  }

  Future<void> deleteSavedRequest(String id) async {
    final useCase = ref.read(deleteSavedApiRequestUseCaseProvider);
    final result = await useCase(id);

    result.match(
      (failure) => state = state.copyWith(failure: failure),
      (_) => loadSavedRequests(),
    );
  }
}
