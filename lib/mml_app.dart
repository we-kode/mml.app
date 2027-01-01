import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/settings/app_language.dart';
import 'package:mml_app/services/common/messenger.dart';
import 'package:mml_app/services/common/router.dart';
import 'package:mml_app/services/settings/appearance.dart';

/// Application for My Media Lib.
class MMLApp extends StatelessWidget {
  /// Initializes the instance.
  const MMLApp({super.key});

  /// Creates the app with the necessary configurations.
  @override
  Widget build(BuildContext context) {
    final appearance = AppearanceService.getInstance();
    return ListenableBuilder(
      listenable: appearance,
      builder: (context, _) => _buildApp(appearance),
    );
  }

  Widget _buildApp(AppearanceService appearance) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      onGenerateTitle: (BuildContext context) =>
          AppLocalizations.of(context)!.appTitle,

      // Specify key for the snackbar at the bottom of the app.
      scaffoldMessengerKey: MessengerService.getInstance().snackbarKey,

      // Configure theme data.
      theme: appearance.theme(Brightness.light),
      darkTheme: appearance.theme(Brightness.dark),
      themeMode: appearance.themeMode,
      locale: appearance.language.locale,

      // Configure the main navigator of the app.
      navigatorKey: RouterService.getInstance().navigatorKey,
      initialRoute: RouterService.getInstance().initialRoute,
      routes: RouterService.getInstance().routes,

      // Configure the localizations of the app.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],

      // Provides the theme and localizations to packages, which still use
      // the material library of the Flutter SDK.
      // ignore: deprecated_member_use
      builder: (context, child) => MaterialUiCompatibilityBridge(child: child!),
      supportedLocales: AppLanguage.supportedLocales,
    );
  }
}
