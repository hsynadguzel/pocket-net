import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lanlens/core/error/failures.dart';
import 'package:lanlens/core/theme/app_theme.dart';
import 'package:lanlens/features/rest_client/domain/entities/entities.dart';
import 'package:lanlens/features/rest_client/domain/repositories/rest_client_repository.dart';
import 'package:lanlens/features/rest_client/domain/usecases/delete_saved_api_request_usecase.dart';
import 'package:lanlens/features/rest_client/domain/usecases/get_saved_api_requests_usecase.dart';
import 'package:lanlens/features/rest_client/domain/usecases/parse_curl_command_usecase.dart';
import 'package:lanlens/features/rest_client/domain/usecases/save_api_request_usecase.dart';
import 'package:lanlens/features/rest_client/domain/usecases/send_http_request_usecase.dart';
import 'package:lanlens/features/rest_client/presentation/pages/rest_client_page.dart';
import 'package:lanlens/features/rest_client/presentation/providers/rest_client_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockRestClientRepository extends Mock
    implements RestClientRepository {}

void main() {
  late _MockRestClientRepository mockRepo;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    registerFallbackValue(const HttpRequestEntity(id: 'fallback'));
  });

  setUp(() {
    mockRepo = _MockRestClientRepository();
    when(() => mockRepo.getSavedRequests()).thenAnswer(
      (_) async => const Right<Failure, List<HttpRequestEntity>>([]),
    );
  });

  Widget buildSubject() {
    return ProviderScope(
      overrides: [
        sendHttpRequestUseCaseProvider.overrideWithValue(
          SendHttpRequestUseCase(mockRepo),
        ),
        parseCurlCommandUseCaseProvider.overrideWithValue(
          const ParseCurlCommandUseCase(),
        ),
        saveApiRequestUseCaseProvider.overrideWithValue(
          SaveApiRequestUseCase(mockRepo),
        ),
        getSavedApiRequestsUseCaseProvider.overrideWithValue(
          GetSavedApiRequestsUseCase(mockRepo),
        ),
        deleteSavedApiRequestUseCaseProvider.overrideWithValue(
          DeleteSavedApiRequestUseCase(mockRepo),
        ),
      ],
      child: MaterialApp(
        themeMode: ThemeMode.dark,
        darkTheme: AppTheme.darkTheme,
        home: const Scaffold(body: RestClientPage()),
      ),
    );
  }

  testWidgets('sends request and renders status, latency, size, and JSON response', (
    WidgetTester tester,
  ) async {
    when(() => mockRepo.sendRequest(any())).thenAnswer(
      (_) async => const Right<Failure, HttpResponseEntity>(
        HttpResponseEntity(
          statusCode: 200,
          statusMessage: 'OK',
          headers: {
            'content-type': ['application/json'],
          },
          rawBody: '{"service":"pocketnet"}',
          prettyBody: '{\n  "service": "pocketnet"\n}',
          bodyBytesLength: 23,
          timings: RequestTimings(
            dnsLookupMs: 4,
            tcpHandshakeMs: 9,
            ttfbMs: 31,
            contentDownloadMs: 6,
            totalMs: 37,
          ),
          isJson: true,
        ),
      ),
    );

    await tester.pumpWidget(buildSubject());

    await tester.enterText(
      find.byType(TextField).first,
      'https://api.pocketnet.dev/status',
    );
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(find.text('200 OK'), findsOneWidget);
    expect(find.text('37 ms'), findsOneWidget);
    expect(find.text('23 B'), findsOneWidget);
  });

  testWidgets('imports cURL command and populates URL and method', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildSubject());

    await tester.tap(find.text('Import cURL'));
    await tester.pumpAndSettle();

    final sheetField = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextField),
    );
    await tester.enterText(
      sheetField,
      "curl -X DELETE https://api.example.com/v1/tokens/99 -H 'Authorization: Bearer abc'",
    );

    await tester.tap(find.text('Parse & Populate Request'));
    await tester.pumpAndSettle();

    expect(find.text('https://api.example.com/v1/tokens/99'), findsOneWidget);
    expect(find.text('DELETE'), findsOneWidget);
    expect(find.text('Auth •'), findsOneWidget);
  });
}
