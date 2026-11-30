import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/view_models/init_once.dart';
import 'package:mml_app/models/client_registration.dart';
import 'package:mml_app/services/client.dart';
import 'package:mml_app/services/router.dart';
import 'package:mml_app/services/secure_storage.dart';
import 'package:mml_app/util/rsa.dart';
import 'package:mml_app/view_models/main.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// View model for the register screen.
class RegisterViewModel extends ChangeNotifier with InitOnce {
  /// Route of the register screen.
  static const String route = '/register';

  /// [RegistrationState] of the current process.
  late RegistrationState _state;

  /// [SecureStorageService] used to load data from the secure storage.
  final SecureStorageService _storage = SecureStorageService.getInstance();

  /// [ClientService] that is used to register the client.
  final ClientService _clientService = ClientService.getInstance();

  /// Key of the user register form.
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// Users first name who wants to register a device.
  String? firstName;

  /// Users last name who wants to register a device.
  String? lastName;

  /// The identifier of the device.
  late String deviceIdentifier;

  /// Initializes the registration screen and generates a new RSA-Key if
  /// a new registration should be executed. Repeated calls return the first
  /// result.
  Future<bool> init(BuildContext context) =>
      initOnce(context, () => _initialize(context));

  Future<bool> _initialize(BuildContext context) async {
    return Future<bool>.microtask(() async {
      if (await _storage.has(SecureStorageService.accessTokenStorageKey)) {
        try {
          var isRegistered = await _clientService.isClientRegistered();
          if (isRegistered) {
            Future.microtask(() async {
              await afterRegistration();
            });

            return false;
          }
        } catch (e) {
          if (e is! DioException ||
              e.response?.statusCode != HttpStatus.unauthorized) {
            Future.microtask(() async {
              await afterRegistration();
            });

            return false;
          }
        }
      }

      if (Platform.isAndroid) {
        deviceIdentifier = (await DeviceInfoPlugin().androidInfo).model;
      }

      if (Platform.isIOS) {
        deviceIdentifier = (await DeviceInfoPlugin().iosInfo).utsname.machine;
      }

      state = RegistrationState.rsa;
      Future.microtask(() async {
        await generateKeys();
      });

      return true;
    });
  }

  /// Generates rsa key.
  ///
  /// Sets the [RegistrationState] to error if the keys can not be generated.
  Future generateKeys() async {
    try {
      final keyPair = await Rsa.generate();

      await _storage.set(
        SecureStorageService.rsaPrivateStorageKey,
        keyPair.privateKey,
      );
      await _storage.set(
        SecureStorageService.rsaPublicStorageKey,
        keyPair.publicKey,
      );

      await _storage.ensureCryptoKey();

      state = RegistrationState.init;
    } catch (e) {
      state = RegistrationState.error;
    }
  }

  /// Continues the registration after an error with the failed step.
  Future retry() async {
    if (await _storage.has(SecureStorageService.rsaPrivateStorageKey)) {
      state = RegistrationState.scan;
      return;
    }

    state = RegistrationState.rsa;
    await generateKeys();
  }

  /// Redirects the route with main route after successful registration.
  Future afterRegistration() async {
    await RouterService.getInstance().pushReplacementNamed(MainViewModel.route);
  }

  /// Sets the registration state of the process to the passed [state].
  set state(RegistrationState state) {
    _state = state;
    notifyListeners();
  }

  /// Returns the info message of the current [state] in the current locale.
  String get infoMessage => switch (_state) {
    RegistrationState.rsa => locales.registrationRSA,
    RegistrationState.init => locales.registrationEnterName,
    RegistrationState.scan => locales.registrationScan,
    RegistrationState.register => locales.registrationProgress,
    RegistrationState.error => locales.registrationError,
    RegistrationState.success => locales.registrationSuccess,
  };

  /// Returns the current [state] of the registration process.
  RegistrationState get state {
    return _state;
  }

  /// Tries to register the client if a new [barcode] gets scanned.
  void register(Barcode barcode) async {
    if (barcode.rawValue == null) {
      return;
    }

    ClientRegistration? clientRegistration = ClientRegistration.fromString(
      barcode.rawValue!,
    );

    if (clientRegistration == null) {
      return;
    }

    state = RegistrationState.register;

    try {
      await _clientService.register(
        clientRegistration,
        "${firstName!.trim()} ${lastName!.trim()}",
        deviceIdentifier,
      );
      state = RegistrationState.success;
    } catch (e) {
      state = RegistrationState.error;
    }
  }

  /// Validates the given [name] and returns an error message or null if
  /// the [name] is valid.
  String? validateFirstName(String? name) {
    return (firstName ?? '').isNotEmpty ? null : locales.invalidFirstName;
  }

  /// Validates the given [name] and returns an error message or null if
  /// the [name] is valid.
  String? validateLastName(String? name) {
    return (lastName ?? '').isNotEmpty ? null : locales.invalidLastName;
  }

  /// Caches the entered name and sets the [RegistrationState] to scan if values are valid.
  void saveName() async {
    if (formKey.currentState!.validate()) {
      formKey.currentState!.save();
      _state = RegistrationState.scan;
      notifyListeners();
    }
  }
}

/// State of the registration process.
enum RegistrationState { rsa, init, scan, register, error, success }
