import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/models/client/privacy_choices.dart';
import 'package:mml_app/services/client/privacy_consent.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/types/common/storage_key.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final store = SecureStorageService.getInstance();
  late List<Map<String, dynamic>> sent;
  late PrivacyChoices current;
  late Object? error;
  late Future<void> Function()? whileSending;

  PrivacyConsentService create() => PrivacyConsentService.test(
    store,
    (consent) async {
      if (error != null) throw error!;
      sent.add(consent);
      await whileSending?.call();
    },
    () async => current,
    (choices) async => current = choices,
  );

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    sent = [];
    current = const PrivacyChoices();
    error = null;
    whileSending = null;
  });

  test('is open, until the user answers the current version', () async {
    final service = create();
    expect(await service.isAnswered(), isFalse);

    await service.answer(PrivacyChoices.all);
    expect(await service.isAnswered(), isTrue);
    expect(current.toJson().values, everyElement(isTrue));

    await store.setJson(StorageKey.privacyConsent, {
      'version': PrivacyConsentService.version - 1,
    });
    expect(await service.isAnswered(), isFalse);
  });

  test('is asked again after the registration was removed', () async {
    final service = create();
    await service.answer(PrivacyChoices.all);

    await store.clearTokens();

    expect(await service.isAnswered(), isFalse);
  });

  test('records the answer once and every later change', () async {
    final service = create();
    await service.answer(const PrivacyChoices(statistics: true));
    await pumpEventQueue();
    await service.send();

    expect(sent.single, {
      'version': PrivacyConsentService.version,
      'onlineStatus': false,
      'favoriteBackup': false,
      'settingsBackup': false,
      'statistics': true,
      'answeredAt': isA<String>(),
    });

    current = const PrivacyChoices();
    await service.changed();
    await pumpEventQueue();

    expect(sent, hasLength(2));
    expect(sent.last['statistics'], isFalse);
  });

  test('records no change before the consent is answered', () async {
    final service = create();
    await service.changed();
    await pumpEventQueue();

    expect(sent, isEmpty);
    expect(await service.isAnswered(), isFalse);
  });

  test('sends the answer later, if the server is not reachable', () async {
    error = DioException(requestOptions: RequestOptions());
    await create().answer(PrivacyChoices.all);
    await pumpEventQueue();
    error = null;

    await create().send();

    expect(sent, hasLength(1));
  });

  testWidgets('sends the answer by itself, when the connection is back', (
    tester,
  ) async {
    error = DioException(requestOptions: RequestOptions());
    final service = create();
    await service.answer(PrivacyChoices.all);
    await tester.pump();
    expect(await service.isAnswered(), isTrue);
    expect(sent, isEmpty);

    error = null;
    await tester.pump(PrivacyConsentService.retryDelays.first);
    await tester.pump();

    expect(sent, hasLength(1));
  });

  test('sends a change made while the answer is sent', () async {
    final service = create();
    whileSending = () async {
      whileSending = null;
      current = const PrivacyChoices();
      await Future<void>.delayed(const Duration(milliseconds: 2));
      await service.changed();
    };

    await service.answer(PrivacyChoices.all);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(sent.map((c) => c['onlineStatus']), [true, false]);
    expect((await store.getJson(StorageKey.privacyConsent))['sent'], isTrue);
  });

  test('stops for the session on servers without the consent', () async {
    final options = RequestOptions();
    error = DioException(
      requestOptions: options,
      response: Response(requestOptions: options, statusCode: 404),
    );
    final service = create();
    await service.answer(PrivacyChoices.all);
    await pumpEventQueue();
    error = null;
    await service.send();
    expect(sent, isEmpty);

    // after an update of the server the next start sends it
    await create().send();
    expect(sent, hasLength(1));
  });
}
