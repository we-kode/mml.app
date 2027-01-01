import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/player/transcript_sheet.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/services/records/transcript.dart';

class _Server extends Fake implements ApiService {
  /// Answers by path, a status code answers with an error of that status.
  final Map<String, dynamic> answers = {};

  /// The requested paths and query parameters.
  final List<(String, Map<String, dynamic>?)> requests = [];

  @override
  Future<Response<T>> request<T>(
    String path, {
    data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Options? options,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    String apiVersion = '2.0',
  }) async {
    requests.add((path, queryParameters));
    final requestOptions = RequestOptions(path: path);
    final answer = answers[path];
    if (answer is int) {
      throw DioException(
        requestOptions: requestOptions,
        response: Response(requestOptions: requestOptions, statusCode: answer),
      );
    }

    return Response<T>(requestOptions: requestOptions, data: answer as T);
  }
}

void main() {
  late _Server server;
  late TranscriptService service;

  setUp(() {
    server = _Server();
    service = TranscriptService.withApi(server);
  });

  test('servers without AI processing offer no similar records', () async {
    server.answers['/media/ai/status'] = 404;

    await service.refresh();

    expect(service.supported.value, isFalse);
  });

  test('servers with AI processing offer similar records', () async {
    server.answers['/media/ai/status'] = {'enabled': false};

    await service.refresh();

    expect(service.supported.value, isTrue);
  });

  test('keeps the state while the server cannot be reached', () async {
    server.answers['/media/ai/status'] = {'enabled': true};
    await service.refresh();
    server.answers['/media/ai/status'] = 503;

    await service.refresh();

    expect(service.supported.value, isTrue);
  });

  test('a record without text has none', () async {
    server.answers['/media/record/a/transcript'] = 404;

    expect(await service.transcript('a'), isNull);
  });

  test('loads the prepared text', () async {
    server.answers['/media/record/a/transcript'] = {
      'rawText': 'raw',
      'text': 'prepared',
    };

    expect((await service.transcript('a'))!.text, 'prepared');
  });

  test('loads similar records', () async {
    server.answers['/media/record/a/similar'] = {
      'totalCount': 1,
      'items': [
        {
          'recordId': 'b',
          'checksum': 'c',
          'title': 'Live',
          'hasTranscript': true,
        },
      ],
    };

    var records = await service.similar('a');

    expect(records.single.title, 'Live');
    expect(records.single.hasTranscript, isTrue);
    expect(server.requests.single.$2, {'take': '20'});
  });

  test('records of servers without AI processing have no text', () {
    expect(Record.fromJson({'recordId': 'a'}).hasTranscript, isFalse);
    expect(
      Record(recordId: 'a', checksum: 'c', hasTranscript: true).toJson(),
      isNot(contains('hasTranscript')),
    );
  });

  testWidgets('formats labels, quotes and key points of the text', (
    tester,
  ) async {
    server.answers['/media/record/a/transcript'] = {
      'text': '[Summary]\nShort.\n[Quotes] > A quote\n- A point',
    };
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => TranscriptSheet.show(
                context,
                Record(recordId: 'a', checksum: 'c', title: 'Speech'),
                loader: service.transcript,
                shareable: (_) async => false,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Speech'), findsOneWidget);
    expect(find.text('Summary'), findsOneWidget);
    expect(find.text('[Summary]'), findsNothing);
    expect(find.text('Quotes'), findsOneWidget);
    expect(find.text('A quote'), findsOneWidget);
    expect(find.text('A point'), findsOneWidget);
  });

  Future<void> showSheet(WidgetTester tester, bool shareable) async {
    server.answers['/media/record/a/transcript'] = {'text': 'Line'};
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: TranscriptSheet(
            record: Record(recordId: 'a', checksum: 'c', title: 'Song'),
            loader: service.transcript,
            shareable: (_) async => shareable,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the text of a shareable record can be shared and copied', (
    tester,
  ) async {
    await showSheet(tester, true);

    expect(find.byTooltip('Share text'), findsOneWidget);
    expect(find.byType(SelectionArea), findsOneWidget);
  });

  testWidgets('the text of other records can neither be shared nor copied', (
    tester,
  ) async {
    await showSheet(tester, false);

    expect(find.text('Line'), findsOneWidget);
    expect(find.byTooltip('Share text'), findsNothing);
    expect(find.byType(SelectionArea), findsNothing);
  });

  testWidgets('shows a hint without text', (tester) async {
    server.answers['/media/record/a/transcript'] = 404;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: TranscriptSheet(
            record: Record(recordId: 'a', checksum: 'c', title: 'Song'),
            loader: service.transcript,
            shareable: (_) async => false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('There is no text for this record.'), findsOneWidget);
  });
}
