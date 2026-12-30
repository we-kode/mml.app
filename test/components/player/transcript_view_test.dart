import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/player/transcript_view.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/models/records/transcript.dart';

void main() {
  testWidgets('shows labels as bold headings larger than the text', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TranscriptView(
            record: Record(recordId: 'id', checksum: 'c', title: 'Song'),
            loader: (_) async => const Transcript(
              text: '[Verse 1] First **line**\n\n**[Chorus]**\nSecond line',
            ),
            shareable: (_) async => false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.text('Chorus'));
    final body = Theme.of(context).textTheme.bodyLarge!;
    for (final label in ['Verse 1', 'Chorus']) {
      final style = tester.widget<Text>(find.text(label)).style!;
      expect(style.fontWeight, FontWeight.w700);
      expect(style.fontSize, greaterThanOrEqualTo(body.fontSize!));
    }
    expect(find.text('First line'), findsOneWidget);
    expect(find.text('Second line'), findsOneWidget);
    expect(find.textContaining('['), findsNothing);
    expect(find.textContaining('**'), findsNothing);
  });
}
