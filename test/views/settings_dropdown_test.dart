import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/lib_color_schemes.g.dart';
import 'package:mml_app/theme/wkd_theme.dart';
import 'package:mml_app/view_models/settings/settings.dart';

void main() {
  testWidgets(
    'settings dropdowns and filled mode buttons have the same height',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: wkdTheme(lightColorScheme, lightStatusColors),
          home: Scaffold(
            body: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SegmentedButton<int>(
                  key: const Key('mode'),
                  style: SettingsViewModel.modeButtonStyle,
                  segments: const [
                    ButtonSegment(value: 0, icon: Icon(Icons.add)),
                    ButtonSegment(value: 1, icon: Icon(Icons.add)),
                  ],
                  selected: const {0},
                ),
                DropdownMenu<int>(
                  key: const Key('dropdown'),
                  width: SettingsViewModel.dropdownWidth,
                  inputDecorationTheme: SettingsViewModel.dropdownDecoration(
                    wkdTheme(lightColorScheme, lightStatusColors),
                  ),
                  leadingIcon: const Icon(Icons.circle),
                  initialSelection: 0,
                  dropdownMenuEntries: const [
                    DropdownMenuEntry(value: 0, label: 'Standard'),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      for (final platform in [TargetPlatform.android, TargetPlatform.windows]) {
        debugDefaultTargetPlatformOverride = platform;
        await tester.pumpAndSettle();
        expect(
          tester.getSize(find.byKey(const Key('dropdown'))).height,
          SettingsViewModel.controlHeight,
          reason: platform.name,
        );
        expect(
          tester.getSize(find.byKey(const Key('mode'))).height,
          SettingsViewModel.controlHeight,
          reason: platform.name,
        );
        // The segments fill the whole height, so the selected one is filled.
        for (final segment in tester.widgetList(
          find.descendant(
            of: find.byKey(const Key('mode')),
            matching: find.byType(TextButton),
          ),
        )) {
          expect(
            tester.getSize(find.byWidget(segment)).height,
            SettingsViewModel.controlHeight,
            reason: platform.name,
          );
        }
      }
      debugDefaultTargetPlatformOverride = null;
    },
  );
}
