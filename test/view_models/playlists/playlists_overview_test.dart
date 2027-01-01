import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_app/models/common/action_export.dart';
import 'package:mml_app/view_models/playlists/overview.dart';

void main() {
  final now = DateTime(2026, 12, 1, 14, 5, 9);

  group('export file name', () {
    test('is the name of a single list', () {
      expect(
        PlaylistViewModel.exportFileName(['Road trip'], now),
        'Road trip.mml',
      );
    });

    test('replaces characters, which are not allowed in file names', () {
      expect(
        PlaylistViewModel.exportFileName(['a/b\\c:d*e?f"g<h>i|j\tk'], now),
        'a_b_c_d_e_f_g_h_i_j_k.mml',
      );
    });

    test('is the time for several lists or unusable names', () {
      expect(
        PlaylistViewModel.exportFileName(['A', 'B'], now),
        '2026-12-01_140509.mml',
      );
      expect(
        PlaylistViewModel.exportFileName(['  '], now),
        '2026-12-01_140509.mml',
      );
      expect(
        PlaylistViewModel.exportFileName(['.hidden'], now),
        '2026-12-01_140509.mml',
      );
    });
  });

  test('export shows the share icon of the platform', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(ExportAction().icon.icon, Symbols.ios_share);
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(ExportAction().icon.icon, Symbols.share);
    debugDefaultTargetPlatformOverride = null;
  });
}
