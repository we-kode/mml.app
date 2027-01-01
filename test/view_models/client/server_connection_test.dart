import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/client/connection_settings.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/types/common/storage_key.dart';
import 'package:mml_app/view_models/client/server_connection.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('init runs once while the theme animates to dark mode', (
    tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final vm = ServerConnectionViewModel();
    var runs = 0;
    vm.addListener(() => runs++);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.light),
        darkTheme: ThemeData(brightness: Brightness.dark),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ChangeNotifierProvider<ServerConnectionViewModel>.value(
          value: vm,
          builder: (context, _) {
            // The start screens depend on the theme like this builder.
            Theme.of(context);
            return FutureBuilder(
              future: vm.init(context),
              builder: (context, snapshot) => const SizedBox(),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();

    expect(runs, 1);
  });

  testWidgets('texts follow a change of the system language without a new '
      'init', (tester) async {
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.platformDispatcher.localesTestValue = [const Locale('en')];
    final vm = ServerConnectionViewModel();
    var runs = 0;
    vm.addListener(() => runs++);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: ChangeNotifierProvider<ServerConnectionViewModel>.value(
          value: vm,
          builder: (context, _) => FutureBuilder(
            future: vm.init(context),
            builder: (context, snapshot) =>
                Text(snapshot.hasData ? vm.infoMessage : ''),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(
        lookupAppLocalizations(const Locale('en')).updateConnectionSettingsScan,
      ),
      findsOne,
    );

    tester.platformDispatcher.localesTestValue = [const Locale('de')];
    await tester.pumpAndSettle();

    expect(
      find.text(
        lookupAppLocalizations(const Locale('de')).updateConnectionSettingsScan,
      ),
      findsOne,
    );
    expect(runs, 1);
  });

  test('asks before a foreign server receives anything', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues({
      StorageKey.serverName.key: 'real.example.com',
      StorageKey.appKey.key: 'appKey',
    });
    final vm = ServerConnectionViewModel()..state = UpdateState.scan;
    final asked = <(String, bool)>[];

    await vm.updateConnectionSettings(
      Barcode(
        rawValue: ConnectionSettings(
          apiKey: 'x',
          serverName: 'evil.example.com',
        ).toString(),
      ),
      (serverName, isTrusted) async {
        asked.add((serverName, isTrusted));
        return false;
      },
    );

    expect(asked, [('evil.example.com', false)]);
    expect(vm.state, UpdateState.scan);
    final storage = SecureStorageService.getInstance();
    expect(await storage.get(StorageKey.serverName), 'real.example.com');
    expect(await storage.get(StorageKey.appKey), 'appKey');
  });

  testWidgets('init returns the first result on repeated calls', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );
    final vm = ServerConnectionViewModel();

    expect(identical(vm.init(context), vm.init(context)), isTrue);
    expect(await vm.init(context), isTrue);
  });
}
