import 'dart:io';

import 'package:flutter/services.dart';

/// Platform functions of the network for listening in real time. Only Android
/// implements them; other platforms keep their defaults.
class NetworkService {
  static const MethodChannel _platform = MethodChannel('de.wekode.mml');

  static final NetworkService _instance = NetworkService._();

  NetworkService._();

  /// Returns the singleton instance of the [NetworkService].
  static NetworkService getInstance() => _instance;

  /// Keeps the WLAN in its low latency mode, which keeps the delay of real
  /// time audio low in busy networks, until [releaseLowLatency] is called.
  Future<void> acquireLowLatency() => _invoke('acquireLowLatencyWifi');

  /// Ends the low latency mode of the WLAN.
  Future<void> releaseLowLatency() => _invoke('releaseLowLatencyWifi');

  /// Returns the type of the current network, `wifi`, `mobile` or `other`.
  Future<String> networkType() async =>
      await _invoke<String>('networkType') ?? 'other';

  Future<T?> _invoke<T>(String method) async {
    if (!Platform.isAndroid) {
      return null;
    }

    try {
      return await _platform.invokeMethod<T>(method);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
