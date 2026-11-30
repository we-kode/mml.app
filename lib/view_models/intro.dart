import 'package:material_ui/material_ui.dart';
import 'package:mml_app/view_models/init_once.dart';
import 'package:intl/intl_standalone.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:mml_app/components/intro_playlist_animation.dart';
import 'package:mml_app/components/intro_records_animation.dart';
import 'package:mml_app/components/intro_register_animation.dart';
import 'package:mml_app/services/file.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/router.dart';
import 'package:mml_app/services/secure_storage.dart';
import 'package:mml_app/view_models/register.dart';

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

      var skipTutorial = await _storage.get(
        SecureStorageService.skipIntroStorageKey,
      );

      if (skipTutorial == true.toString()) {
        _nextScreen();
        return false;
      }

      return true;
    });
  }

  /// Manages the user skip or done click event.
  void finish() async {
    await _storage.set(
      SecureStorageService.skipIntroStorageKey,
      true.toString(),
    );

    await _nextScreen();
  }

  /// Calls the [RegisterScreen].
  Future _nextScreen() async {
    await RouterService.getInstance().pushReplacementNamed(
      RegisterViewModel.route,
    );
  }

  /// Returns intro pages.
  List<PageViewModel> get pages {
    return [
      PageViewModel(
        title: locales.introTitleRegister,
        body: locales.introTextRegister,
        image: const SizedBox(
          height: 256,
          width: 256,
          child: IntroRegisterAnimation(),
        ),
      ),
      PageViewModel(
        title: locales.introTitleRecords,
        body: locales.introTextRecords,
        image: const SizedBox(
          height: 256,
          width: 256,
          child: IntroRecordsAnimation(),
        ),
      ),
      PageViewModel(
        title: locales.introTitlePlaylist,
        body: locales.introTextPlaylist,
        image: const SizedBox(
          height: 256,
          width: 256,
          child: IntroPlaylistAnimation(),
        ),
      ),
    ];
  }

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
