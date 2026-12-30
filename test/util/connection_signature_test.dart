import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/models/client/connection_settings.dart';
import 'package:mml_app/util/connection_signature.dart';

void main() {
  // Created with openssl, the signature in the format of the server.
  const publicKey =
      'BCwyB/rcFVO6n/cbsHoEGMOvVUFkZervXCVKEAQFqDMRIE1PBy1+ogN8i2cY8zBxih1inG5QJ+L4kOHc2P8Ail4=';
  const signature =
      'VYq953MzsB5YXrc0D+6EmVBqnk7/QfL4Wx35A9AZqX6LzZKrZw7A1lbHULnIruaysxUBPOp1MPxbDXje+2+6Tw==';

  ConnectionSettings settings({
    String serverName = 'new.example.com',
    String apiKey = 'newKey',
    String? signed = signature,
  }) => ConnectionSettings(
    apiKey: apiKey,
    serverName: serverName,
    signature: signed,
  );

  test('accepts only unchanged settings of the known server', () {
    expect(ConnectionSignature.isValid(settings(), publicKey), isTrue);

    final changed = [
      settings(serverName: 'evil.example.com'),
      settings(apiKey: 'other'),
      settings(signed: null),
      settings(signed: 'abc'),
      settings(signed: signature.replaceFirst('V', 'W')),
    ];
    for (final settings in changed) {
      expect(ConnectionSignature.isValid(settings, publicKey), isFalse);
    }
  });

  test('accepts nothing without a valid key', () {
    for (final key in [null, '', 'abc', '!', signature]) {
      expect(ConnectionSignature.isValid(settings(), key), isFalse);
    }
  });

  test('reads codes with and without signature', () {
    final read = ConnectionSettings.fromString(settings().toString());
    expect(read?.signature, signature);

    final old = ConnectionSettings.fromString(
      settings(signed: null).toString(),
    );
    expect(old?.serverName, 'new.example.com');
    expect(old?.signature, isNull);
  });
}
