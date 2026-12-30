import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/extensions/common/bool.dart';
import 'package:mml_app/models/records/record_view_settings.dart';

void main() {
  test('toMap stores flags as sqflite compatible integers', () {
    final map = RecordViewSettings(genre: false, cover: true).toMap();

    expect(map, {
      'genre': 0,
      'album': 1,
      'language': 1,
      'tracknumber': 1,
      'cover': 1,
    });
  });

  test('toMap values round-trip through toBool', () {
    final map = RecordViewSettings(album: false, language: false).toMap();

    expect((map['album'] as int).toBool(), isFalse);
    expect((map['language'] as int).toBool(), isFalse);
    expect((map['genre'] as int).toBool(), isTrue);
  });
}
