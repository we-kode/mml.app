import 'dart:convert';
import 'dart:typed_data';

import 'package:mml_app/models/client/connection_settings.dart';
import 'package:pointycastle/export.dart';

/// Verifies the connection settings, which the identity service signs.
class ConnectionSignature {
  ConnectionSignature._();

  /// Returns whether the [settings] are signed by the server with the
  /// [publicKey], a base64 encoded uncompressed point on the curve P-256.
  static bool isValid(ConnectionSettings settings, String? publicKey) {
    final signature = settings.signature;
    if (signature == null || publicKey == null) {
      return false;
    }

    try {
      final curve = ECCurve_secp256r1();
      final bytes = base64Decode(signature);
      if (bytes.length != 64) {
        return false;
      }

      final verifier = ECDSASigner(SHA256Digest())
        ..init(
          false,
          PublicKeyParameter<ECPublicKey>(
            ECPublicKey(
              curve.curve.decodePoint(base64Decode(publicKey)),
              curve,
            ),
          ),
        );
      final content =
          'mml-connection-v1\n${settings.serverName}\n${settings.apiKey}';
      return verifier.verifySignature(
        Uint8List.fromList(utf8.encode(content)),
        ECSignature(_toInt(bytes.sublist(0, 32)), _toInt(bytes.sublist(32))),
      );
    } on Exception {
      return false;
    } on ArgumentError {
      return false;
    }
  }

  static BigInt _toInt(List<int> bytes) => bytes.fold(
    BigInt.zero,
    (value, byte) => (value << 8) | BigInt.from(byte),
  );
}
