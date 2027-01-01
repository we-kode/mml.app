import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/view_models/common/init_once.dart';
import 'package:intl/intl_standalone.dart';
import 'package:mml_app/services/common/file.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/common/router.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/view_models/client/register.dart';
import 'package:mml_app/types/common/storage_key.dart';

/// View model for the intro screen.
class IntroViewModel extends ChangeNotifier with InitOnce {
  /// Route for the intro screen.
  static const String route = '/intro';

  /// [SecureStorageService] used to load data from secure store.
  final SecureStorageService _storage = SecureStorageService.getInstance();

  /// Initialize the view model. Repeated calls return the first result.
  Future<bool> init(BuildContext context) =>
      initOnce(context, () => _initialize(context));

  Future<bool> _initialize(BuildContext context) async {
    return Future<bool>.microtask(() async {
      if (!context.mounted) {
        return false;
      }

      _initApp(context);

      if (await skipIntro()) {
        _nextScreen();
        return false;
      }

      return true;
    });
  }

  /// Returns whether the intro was finished before. An unreadable storage was
  /// used before, so its user already knows the intro.
  @visibleForTesting
  Future<bool> skipIntro() async {
    try {
      return await _storage.getFlag(StorageKey.skipIntro);
    } on PlatformException {
      return true;
    }
  }

  /// Manages the user skip or done click event.
  void finish() async {
    await _storage.setFlag(StorageKey.skipIntro, true);

    await _nextScreen();
  }

  /// Calls the [RegisterScreen].
  Future _nextScreen() async {
    await RouterService.getInstance().pushReplacementNamed(
      RegisterViewModel.route,
    );
  }

  /// Returns the title and the text of each intro page.
  List<(String, String)> get pages => [
    (locales.introTitleWelcome, locales.introTextWelcome),
    (locales.introTitleRegister, locales.introTextRegister),
    (locales.introTitleRecords, locales.introTextRecords),
    (locales.introTitlePlaylist, locales.introTextPlaylist),
  ];

  /// Inits the app. All initializing processes run here.
  Future _initApp(BuildContext context) async {
    final audioHandler = PlayerService.getInstance().initializeAudioHandler(
      context,
    );
    await findSystemLocale();
    await FileService.getInstance().createFolder();
    try {
      await audioHandler;
    } catch (_) {
      // The initialization is started again on the next playback.
    }
  }
}
