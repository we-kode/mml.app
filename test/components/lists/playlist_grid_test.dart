import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/lists/playlist_grid.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/common/action_export.dart';
import 'package:mml_app/models/common/filter.dart';
import 'package:mml_app/models/common/selected_items_action.dart';
import 'package:mml_app/models/playlists/playlist.dart';

void main() {
  late SelectedItemsAction selection;
  late ExportAction export;
  late List<int?> selected;
  late List<int?> opened;
  late List<(String, List<int?>)> actions;

  List<int?> ids(List<Playlist> playlists) => [for (final p in playlists) p.id];

  Future<void> pump(WidgetTester tester, {bool ends = true}) async {
    selection = SelectedItemsAction(const Icon(Symbols.delete));
    export = ExportAction();
    selected = [];
    opened = [];
    actions = [];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: PlaylistGrid(
            filter: Filter(),
            load: (_) async => [
              Playlist(id: 1, name: 'First'),
              Playlist(id: 2, name: 'Second'),
            ],
            records: (_) async => [],
            onOpen: (playlist) => opened.add(playlist.id),
            selectedItemsAction: selection,
            exportAction: export,
            onSelectionChanged: (playlists) => selected = ids(playlists),
            onAction: (actionId, playlists) async {
              actions.add((actionId, ids(playlists)));
              return ends;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a long press selects playlists to share them', (tester) async {
    await pump(tester);
    await tester.tap(find.text('First'));
    expect(opened, [1]);

    await tester.longPress(find.text('First'));
    await tester.pumpAndSettle();
    expect((selection.enabled, selection.count), (true, 1));
    expect(find.byIcon(Symbols.check_circle), findsOneWidget);
    expect(find.byIcon(Symbols.circle), findsOneWidget);

    // While selecting, a tap no longer opens a playlist.
    await tester.tap(find.text('Second'));
    await tester.pumpAndSettle();
    expect(selected, [1, 2]);
    expect(opened, [1]);

    export.actionPerformed = true;
    await tester.pumpAndSettle();
    expect(actions.single.$1, ExportAction.actionId);
    expect(actions.single.$2, [1, 2]);
    expect(selection.enabled, isFalse);
    expect(selected, isEmpty);
    expect(find.byIcon(Symbols.check_circle), findsNothing);
  });

  testWidgets('a cancelled action keeps the selection', (tester) async {
    await pump(tester, ends: false);
    await tester.longPress(find.text('Second'));
    await tester.pumpAndSettle();

    selection.actionPerformed = true;
    await tester.pumpAndSettle();
    expect(actions.single.$1, SelectedItemsAction.actionId);
    expect((selection.enabled, selected.single), (true, 2));

    selection.clear();
    await tester.pumpAndSettle();
    expect(selected, isEmpty);
  });
}
