import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/components/common/profile_tile.dart';
import 'package:mml_app/models/settings/settings_entry.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('takes up to two initials of the name', () {
    expect(ProfileTile.initials('anna maria berg'), 'AM');
    expect(ProfileTile.initials('  Jo '), 'J');
    expect(ProfileTile.initials(''), '');
  });

  test('finds a setting by its title and hint', () {
    const entry = SettingsEntry(
      'Start in the mini player',
      SizedBox(),
      subtitle: 'Otherwise a record opens the full player.',
    );

    expect(entry.matches('mini'), isTrue);
    expect(entry.matches('full player'), isTrue);
    expect(entry.matches('cover'), isFalse);
  });
}
