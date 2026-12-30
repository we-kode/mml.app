import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/components/lists/async_list_view.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/common/model_list.dart';
import 'package:mml_app/models/records/record.dart';

void main() {
  const count = 1000;
  const albumSize = 20;
  late List<Record> records;
  late List<int> loads;

  Record record(int index) => Record(
    checksum: 'c$index',
    recordId: 'r$index',
    title: 'Title $index',
    date: DateTime.utc(2026, 11, 4),
    album: 'Album ${index ~/ albumSize}',
    albumId: 'a${index ~/ albumSize}',
  );

  Future<void> show(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: AsyncListView(
          title: 'records',
          loadData:
              ({String? filter, int? offset, int? take, dynamic subfilter}) {
                loads.add(offset!);
                final end = (offset + take!).clamp(0, count);
                return Future.value(
                  ModelList(records.sublist(offset, end), offset, count),
                );
              },
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  ScrollPosition position(WidgetTester tester) => tester
      .state<ScrollableState>(
        find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        ),
      )
      .position;

  /// Indices of the visible titles.
  List<int> visibleTitles() => find
      .textContaining(RegExp(r'^Title \d+$'))
      .evaluate()
      .map((e) => int.parse((e.widget as Text).data!.substring(6)))
      .toList();

  double top(Element element) =>
      (element.renderObject! as RenderBox).localToGlobal(Offset.zero).dy;

  /// Expects every visible album header directly above the album's first item.
  void expectHeadersAtAlbumStart(WidgetTester tester) {
    final headers = find.textContaining(RegExp(r': Album \d+$')).evaluate();
    final albums = <int>{};
    for (final header in headers) {
      final text = (header.widget as Text).data!;
      final album = int.parse(RegExp(r'\d+$').firstMatch(text)!.group(0)!);
      expect(albums.add(album), isTrue, reason: 'album $album shown twice');
      final first = find.text('Title ${album * albumSize}');
      expect(first, findsOneWidget, reason: 'header of album $album');
      final below = tester.getTopLeft(first).dy - top(header);
      expect(below, inExclusiveRange(0, 60));
    }
  }

  setUp(() {
    records = [for (var i = 0; i < count; i++) record(i)];
    loads = [];
  });

  testWidgets('scrolling through the list loads all items without gaps', (
    tester,
  ) async {
    await show(tester);

    await tester.scrollUntilVisible(
      find.text('Title ${count - 1}'),
      300,
      maxScrolls: 1000,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Title ${count - 1}'), findsOneWidget);
    expect(loads.length, lessThan(count ~/ 50));
    expect(loads.toSet().length, loads.length);
  });

  testWidgets('jumping to the end loads only the target window', (
    tester,
  ) async {
    await show(tester);

    position(tester).jumpTo(position(tester).maxScrollExtent);
    await tester.pumpAndSettle();
    position(tester).jumpTo(position(tester).maxScrollExtent);
    await tester.pumpAndSettle();

    expect(find.text('Title ${count - 1}'), findsOneWidget);
    expect(loads, [0, count - 51]);
  });

  testWidgets('jumping up does not chain loads', (tester) async {
    await show(tester);

    position(tester).jumpTo(position(tester).maxScrollExtent);
    await tester.pumpAndSettle();
    position(tester).jumpTo(position(tester).maxScrollExtent / 2);
    await tester.pumpAndSettle();

    expect(loads.length, 3);
    expect(visibleTitles(), isNotEmpty);
  });

  testWidgets('an album across a load boundary has exactly one header', (
    tester,
  ) async {
    await show(tester);

    // Album 4 contains the items 80 to 99, the first load ends at 99.
    for (var index = 0; index < 200; index += 3) {
      await tester.scrollUntilVisible(
        find.text('Title $index'),
        100,
        scrollable: find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        ),
      );
      await tester.pumpAndSettle();
      expectHeadersAtAlbumStart(tester);
    }

    expect(loads.length, greaterThan(1));
  });

  testWidgets('jumping into an album shows no header within the album', (
    tester,
  ) async {
    await show(tester);

    position(tester).jumpTo(position(tester).maxScrollExtent / 2);
    for (var i = 0; i < 5; i++) {
      await tester.pump();
      expectHeadersAtAlbumStart(tester);
    }
    await tester.pumpAndSettle();
    expect(visibleTitles(), isNotEmpty);
    expectHeadersAtAlbumStart(tester);
  });

  testWidgets('loading items above keeps the visible items in place', (
    tester,
  ) async {
    await show(tester);
    position(tester).jumpTo(position(tester).maxScrollExtent / 2);
    await tester.pumpAndSettle();
    final loadsBefore = loads.length;

    // Scrolls up in small steps, until items above the viewport get loaded.
    for (var i = 0; i < 500 && loads.length == loadsBefore; i++) {
      position(tester).jumpTo(position(tester).pixels - 20);
      await tester.pump();
      final visible = visibleTitles().last;
      final before = tester.getTopLeft(find.text('Title $visible')).dy;
      await tester.pump();
      if (loads.length != loadsBefore) {
        expect(tester.getTopLeft(find.text('Title $visible')).dy, before);
      }
    }
    expect(loads.length, loadsBefore + 1);
    expectHeadersAtAlbumStart(tester);
  });
}
