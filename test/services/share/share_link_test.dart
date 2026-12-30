import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/models/share/share_link.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/services/player/mml_audio_handler.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/player/player_state.dart' as mml;
import 'package:mml_app/services/share/share_link.dart';
import 'package:mml_app/types/common/storage_key.dart';

class _Api extends Fake implements ApiService {
  int requests = 0;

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
    requests++;
    return Response(
      requestOptions: RequestOptions(path: path),
      data: {'token': 't'} as T,
    );
  }
}

const _recordId = 'r1';

class _Handler extends Fake implements MMLAudioHandler {
  @override
  Record? currentRecord = Record(
    recordId: _recordId,
    checksum: '',
    title: 'One',
  );

  @override
  double currentSeekPosition = 1000;
}

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));
  const channel = MethodChannel('dev.fluttercommunity.plus/share');
  late List<String> shared;
  late _Api api;
  late ShareLinkService service;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      StorageKey.serverName.key: 'example.test',
    });
    shared = [];
    api = _Api();
    service = ShareLinkService.withApi(api)
      ..currentSearch = () => ShareLink(filter: 'gospel');
  });

  Future<void> open(
    WidgetTester tester,
    Future<void> Function(BuildContext context) share,
  ) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      shared.add((call.arguments as Map)['uri'] as String);
      return 'done';
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => share(context),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('explains the filter link before it is shared', (tester) async {
    await open(tester, service.shareSearch);

    expect(find.text(locales.shareSearchLinkInfo), findsOneWidget);
    expect(api.requests, 0);

    await tester.tap(
      find.widgetWithText(FilledButton, locales.shareSearchLink),
    );
    await tester.pumpAndSettle();

    expect(api.requests, 1);
    expect(shared, hasLength(1));
  });

  testWidgets('shares no filter link, if the user cancels', (tester) async {
    await open(tester, service.shareSearch);
    await tester.tap(find.text(locales.cancel));
    await tester.pumpAndSettle();

    expect(api.requests, 0);
    expect(shared, isEmpty);
  });

  testWidgets('shares the position at which the button was pressed', (
    tester,
  ) async {
    final handler = _Handler();
    final player = PlayerService.getInstance()
      ..playerState = mml.PlayerState(handler);
    addTearDown(() => player.playerState = null);

    await open(tester, service.shareRecord);
    expect(find.text(locales.sharePlayLinkInfo), findsOneWidget);

    handler.currentSeekPosition = 9000;
    await tester.tap(find.widgetWithText(FilledButton, locales.sharePlayLink));
    await tester.pumpAndSettle();

    final link = ShareLink.fromQuery(
      Uri.parse(shared.single).queryParametersAll,
    );
    expect(link.recordId, _recordId);
    expect(link.positionMs, 1000);
  });
}
