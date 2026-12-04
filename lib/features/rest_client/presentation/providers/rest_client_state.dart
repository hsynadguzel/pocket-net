import '../../../../core/error/failures.dart';
import '../../domain/entities/entities.dart';

/// Immutable UI state for the REST API client module.
class RestClientState {
  const RestClientState({
    required this.request,
    this.response,
    this.failure,
    this.isSending = false,
    this.savedRequests = const [],
    this.isLoadingSaved = false,
    this.noticeMessage,
  });

  factory RestClientState.initial() {
    final now = DateTime.now().microsecondsSinceEpoch.toString();
    return RestClientState(
      request: HttpRequestEntity(
        id: now,
        name: 'Untitled Request',
        method: HttpMethod.get,
        url: '',
      ),
    );
  }

  final HttpRequestEntity request;
  final HttpResponseEntity? response;
  final Failure? failure;
  final bool isSending;
  final List<HttpRequestEntity> savedRequests;
  final bool isLoadingSaved;
  final String? noticeMessage;

  RestClientState copyWith({
    HttpRequestEntity? request,
    HttpResponseEntity? response,
    bool clearResponse = false,
    Failure? failure,
    bool clearFailure = false,
    bool? isSending,
    List<HttpRequestEntity>? savedRequests,
    bool? isLoadingSaved,
    String? noticeMessage,
    bool clearNotice = false,
  }) {
    return RestClientState(
      request: request ?? this.request,
      response: clearResponse ? null : (response ?? this.response),
      failure: clearFailure ? null : (failure ?? this.failure),
      isSending: isSending ?? this.isSending,
      savedRequests: savedRequests ?? this.savedRequests,
      isLoadingSaved: isLoadingSaved ?? this.isLoadingSaved,
      noticeMessage: clearNotice ? null : (noticeMessage ?? this.noticeMessage),
    );
  }
}
