import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/models/client/client_group.dart';
import 'package:mml_app/models/livestreams/livestream_capabilities.dart';
import 'package:mml_app/models/livestreams/livestream_level.dart';
import 'package:mml_app/models/share/share_check.dart';
import 'package:mml_app/models/share/share_link_info.dart';
import 'package:mml_app/models/share/share_settings.dart';

void main() {
  test('reads the server values', () {
    final check = ShareCheck.fromJson({
      'shareable': 3,
      'total': 5,
      'limit': 2,
      'shareableRecords': ['a'],
    });
    expect([check.shareable, check.total, check.limit], [3, 5, 2]);
    expect(check.shareableRecords, ['a']);

    final link = ShareLinkInfo.fromJson({
      'id': 'l',
      'createdAt': '2026-01-01T00:00:00Z',
      'expiresAt': '2026-01-02T00:00:00Z',
      'singleUse': true,
      'allowListening': true,
      'recordCount': 4,
    });
    expect(link.expiresAt, DateTime.utc(2026, 1, 2));
    expect([link.singleUse, link.allowListening], [true, true]);

    final level = LivestreamLevel.fromJson({
      'level': 1,
      'bands': [0, 0.5],
    });
    expect(level.level, 1.0);
    expect(level.bands, [0.0, 0.5]);

    final capabilities = LivestreamCapabilities.fromJson({
      'whep': '/w/{id}',
      'hls': '/h/{id}',
    });
    expect(capabilities.hlsUrl('s', '1').toString(), 'https://s/h/1');
    expect(ClientGroup.fromJson({'id': 'g', 'name': 'Choir'}).name, 'Choir');
    expect(
      ShareSettings.fromJson({'userSettingsAllowed': true}).userSettingsAllowed,
      isTrue,
    );
  });

  test('falls back to the defaults for missing values', () {
    final check = ShareCheck.fromJson({});
    expect([check.shareable, check.total], [0, 0]);
    expect(check.limit, ShareCheck.defaultLimit);
    expect(check.shareableRecords, isEmpty);

    final group = ClientGroup.fromJson({});
    expect([group.id, group.name], ['', '']);

    final level = LivestreamLevel.fromJson({});
    expect(level.level, 0);
    expect(level.bands, isEmpty);

    expect(ShareSettings.fromJson({}).userSettingsAllowed, isFalse);
  });
}
