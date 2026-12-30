import 'package:material_ui/material_ui.dart';
import 'package:mml_app/view_models/common/init_once.dart';
import 'package:mml_app/models/client/connection_settings.dart';
import 'package:mml_app/services/client/client.dart';
import 'package:mml_app/services/common/router.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:mml_app/types/common/storage_key.dart';

/// View model of the server connection update screen.
class ServerConnectionViewModel extends ChangeNotifier with InitOnce {
  /// Route of the server connection screen.
  static String route = '/server_connection';

  /// [UpdateState] of the current process.
  late UpdateState _state;

  /// [SecureStorageService] used to load data from the secure storage.
  final SecureStorageService _storage = SecureStorageService.getInstance();

  /// [ClientService] that is used to check the new connection settings the
  /// client.
  final ClientService _clientService = ClientService.getInstance();

  /// Initializes the update connection settings screen. Repeated calls return
  /// the first result.
  Future<bool> init(BuildContext context) =>
      initOnce(context, () => _initialize(context));

  Future<bool> _initialize(BuildContext context) async {
    return Future<bool>.microtask(() async {
      state = UpdateState.scan;

      return true;
    });
  }

  /// Redirects the route with main route after successful connection update.
  Future afterConnectionUpdate() async {
    await RouterService.getInstance().popNestedRoute();
  }

  /// Sets the update state of the process to the passed [state].
  set state(UpdateState state) {
    _state = state;
    notifyListeners();
  }

  /// Returns the info message of the current [state] in the current locale.
  String get infoMessage => switch (_state) {
    UpdateState.scan => locales.updateConnectionSettingsScan,
    UpdateState.update => locales.updateConnectionSettingsProgress,
    UpdateState.error => locales.updateConnectionSettingsError,
    UpdateState.success => locales.updateConnectionSettingsSuccess,
  };

  /// Returns the current [state] of the update connection settings process.
  UpdateState get state {
    return _state;
  }

  /// Tries to update the server connection settings if a new [barcode] gets
  /// scanned.
  void updateConnectionSettings(Barcode barcode) async {
    if (barcode.rawValue == null) {
      return;
    }

    state = UpdateState.update;

    ConnectionSettings? connectionSettings = ConnectionSettings.fromString(
      barcode.rawValue!,
    );

    if (connectionSettings == null) {
      state = UpdateState.error;
      return;
    }

    try {
      await _storage.set(StorageKey.appKey, connectionSettings.apiKey);
      await _storage.set(StorageKey.serverName, connectionSettings.serverName);
      var isRegistered = await _clientService.isClientRegistered(
        handleErrors: false,
      );
      state = isRegistered ? UpdateState.success : UpdateState.error;
    } catch (e) {
      state = UpdateState.error;
    }
  }
}

/// State of the update connection settings process.
enum UpdateState { scan, update, error, success }
