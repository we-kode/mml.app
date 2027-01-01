import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/types/settings/settings_category.dart';
import 'package:mml_app/types/settings/settings_sync_state.dart';

void main() {
  test('backs up all categories by default', () {
    final state = SettingsSyncState.fromJson({});

    expect(state.enabled, isTrue);
    expect(state.confirmedEnabled, isTrue);
    expect(state.categories, SettingsCategory.values.toSet());
    expect(state.transferRevision, 0);
  });

  test('restores the stored state and drops unknown categories', () {
    final stored = SettingsSyncState(
      enabled: false,
      confirmedEnabled: false,
      changedAt: DateTime.fromMillisecondsSinceEpoch(42),
      categories: {SettingsCategory.list},
      transferRevision: 3,
      clientId: 'client',
    ).toJson();
    stored['categories'] = [...stored['categories'], 'unknown'];

    final state = SettingsSyncState.fromJson(stored);

    expect(state.enabled, isFalse);
    expect(state.confirmedEnabled, isFalse);
    expect(state.changedAt.millisecondsSinceEpoch, 42);
    expect(state.categories, {SettingsCategory.list});
    expect(state.transferRevision, 3);
    expect(state.clientId, 'client');
  });

  test('uses the defaults for invalid values', () {
    final state = SettingsSyncState.fromJson({
      'categories': 'list',
      'transferRevision': '1',
      'changedAt': 'now',
    });

    expect(state.categories, SettingsCategory.values.toSet());
    expect(state.transferRevision, 0);
    expect(state.changedAt.millisecondsSinceEpoch, 0);
  });
}
