import 'dart:async';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/view_models/common/init_once.dart';
import 'package:mml_app/models/client/client_registration.dart';
import 'package:mml_app/services/client/client.dart';
import 'package:mml_app/services/client/privacy_consent.dart';
import 'package:mml_app/services/common/router.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/util/rsa.dart';
import 'package:mml_app/view_models/main/main.dart';
import 'package:mml_app/view_models/client/privacy_consent.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:mml_app/types/common/storage_key.dart';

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

  /// Whether the storage can not be read. It is kept until a new code is
  /// scanned, because the registration may be readable on the next start.
  bool _unreadable = false;

  /// Asks the server, whether the stored registration is valid.
  final Future<bool> Function() _isRegistered;

  /// Removes the registration and the local data of the client.
  final Future<void> Function() _removeRegistration;

  /// Initializes the view model. [isRegistered] and [removeRegistration] can
  /// be replaced in tests.
  RegisterViewModel({
    Future<bool> Function()? isRegistered,
    Future<void> Function()? removeRegistration,
  }) : _isRegistered =
           isRegistered ?? ClientService.getInstance().isClientRegistered,
       _removeRegistration =
           removeRegistration ??
           (() =>
               ClientService.getInstance().removeRegistration(automatic: true));

  /// Key of the user register form.
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  String? _firstName;

  String? _lastName;

  /// Users first name who wants to register a device, without spaces at the
  /// start and the end, which keyboards sometimes add.
  String? get firstName => _firstName;

  set firstName(String? name) {
    _firstName = name?.trim();
    notifyListeners();
  }

  /// Users last name who wants to register a device, without spaces at the
  /// start and the end, which keyboards sometimes add.
  String? get lastName => _lastName;

  set lastName(String? name) {
    _lastName = name?.trim();
    notifyListeners();
  }

  /// Whether the first and the last name are entered, so the registration
  /// can go on.
  bool get canSaveName =>
      (firstName ?? '').isNotEmpty && (lastName ?? '').isNotEmpty;

  /// The identifier of the device.
  late String deviceIdentifier;

  /// Initializes the registration screen and generates a new RSA-Key if
  /// a new registration should be executed. Repeated calls return the first
  /// result.
  Future<bool> init(BuildContext context) =>
      initOnce(context, () => _initialize(context));

  Future<bool> _initialize(BuildContext context) async {
    return Future<bool>.microtask(() async {
      if (await hasRegistration()) {
        unawaited(verifyRegistration());
        Future.microtask(() async {
          await afterRegistration();
        });

        return false;
      }

      if (Platform.isAndroid) {
        deviceIdentifier = (await DeviceInfoPlugin().androidInfo).model;
      }

      if (Platform.isIOS) {
        deviceIdentifier = (await DeviceInfoPlugin().iosInfo).utsname.machine;
      }

      if (_unreadable) {
        state = RegistrationState.init;
        return true;
      }

      state = RegistrationState.rsa;
      Future.microtask(() async {
        await generateKeys();
      });

      return true;
    });
  }

  /// Returns whether a registration is stored. An unreadable storage of
  /// android counts as none, but keeps its values until [register].
  @visibleForTesting
  Future<bool> hasRegistration() async {
    try {
      return await _storage.has(StorageKey.accessToken);
    } on PlatformException {
      if (defaultTargetPlatform != TargetPlatform.android) {
        rethrow;
      }
      _unreadable = true;
      return false;
    }
  }

  /// Asks the server, whether the stored registration is still valid, without
  /// blocking the start of the app. Shows the registration again, if the
  /// server does not know the client anymore, like a failed token refresh
  /// does. Without connection the registration is kept.
  @visibleForTesting
  Future<void> verifyRegistration() async {
    bool registered;
    try {
      registered = await _isRegistered();
    } catch (_) {
      // Unauthorized clients are removed by the api service.
      return;
    }

    if (!registered) {
      await _removeRegistration();
    }
  }

  /// Generates rsa key.
  ///
  /// Sets the [RegistrationState] to error if the keys can not be generated.
  Future generateKeys() async {
    try {
      await _storeKeys();

      state = RegistrationState.init;
    } catch (e) {
      state = RegistrationState.error;
    }
  }

  Future<void> _storeKeys() async {
    final keyPair = await Rsa.generate();

    await _storage.set(StorageKey.rsaPrivate, keyPair.privateKey);
    await _storage.set(StorageKey.rsaPublic, keyPair.publicKey);

    await _storage.ensureCryptoKey();
  }

  /// Continues the registration after an error with the failed step.
  Future retry() async {
    if (_unreadable || await _storage.has(StorageKey.rsaPrivate)) {
      state = RegistrationState.scan;
      return;
    }

    state = RegistrationState.rsa;
    await generateKeys();
  }

  /// Opens the app after a successful registration. Asks for the privacy
  /// consent first, as long as the user did not answer it.
  Future afterRegistration() async {
    final answered = await PrivacyConsentService.getInstance().isAnswered();
    await RouterService.getInstance().pushReplacementNamed(
      answered ? MainViewModel.route : PrivacyConsentViewModel.route,
    );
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
      if (_unreadable) {
        await _storage.reset();
        await _storeKeys();
        _unreadable = false;
      }

      await _clientService.register(
        clientRegistration,
        "$firstName $lastName",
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
