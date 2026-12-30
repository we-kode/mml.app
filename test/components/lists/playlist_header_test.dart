import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/lists/playlist_header.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/records/record.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    List<Record> records,
    List<String> calls,
  ) => tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: PlaylistHeader(
          playlistId: 1,
          records: Future.value(records),
          onPlay: () => calls.add('play'),
          onShuffle: () => calls.add('shuffle'),
        ),
      ),
    ),
  );

  testWidgets('plays the records in order or shuffled', (tester) async {
    final calls = <String>[];
    await show(tester, [Record(recordId: 'r', checksum: '')], calls);
    await tester.pump();

    expect(find.text('1 record'), findsOneWidget);
    await tester.tap(find.text('Play'));
    await tester.tap(find.text('Shuffle'));

    expect(calls, ['play', 'shuffle']);
  });

  testWidgets('offers no playback without records', (tester) async {
    final calls = <String>[];
    await show(tester, [], calls);
    await tester.pump();

    await tester.tap(find.text('Play'));
    expect(calls, isEmpty);
  });
}
