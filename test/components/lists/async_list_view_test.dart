import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/components/lists/list_group_header.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_app/components/dialogs/announcement_banner.dart';
import 'package:mml_app/components/lists/async_list_view.dart';
import 'package:mml_app/components/lists/list_subfilter_view.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/announcements/announcement.dart';
import 'package:mml_app/models/common/filter.dart';
import 'package:mml_app/models/records/id3_tag_filter.dart';
import 'package:mml_app/models/common/model_list.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/models/common/selected_items_action.dart';
import 'package:mml_app/services/announcements/announcements.dart';

class _TagFilter extends ListSubfilterView {
  const _TagFilter(ID3TagFilter filter) : super(filter: filter);

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

void main() {
  final date = DateTime.utc(2026, 11, 4);
  late ID3TagFilter tagFilter;
  late Filter textFilter;
  late List<String?> loads;
  late int selected;

  Future<void> show(
    WidgetTester tester,
    List<Record> records, {
    bool withSubfilter = true,
    SelectedItemsAction? action,
    Listenable? reloadTrigger,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: AsyncListView(
          title: 'records',
          subfilter: withSubfilter ? _TagFilter(tagFilter) : null,
          filter: textFilter,
          selectedItemsAction: action,
          reloadTrigger: reloadTrigger,
          onMultiSelect: (actionId, items) async => false,
          onGroupSelected: () => selected++,
          loadData:
              ({String? filter, int? offset, int? take, dynamic subfilter}) {
                loads.add(filter);
                return Future.value(
                  ModelList(records, offset ?? 0, records.length),
                );
              },
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Record album() => Record(
    checksum: 'c',
    recordId: 'r1',
    title: 'T',
    date: date,
    album: 'A',
    albumId: 'a1',
  );

  setUp(() {
    tagFilter = ID3TagFilter(artists: ['old']);
    textFilter = Filter()..textFilter = 'text';
    loads = [];
    selected = 0;
  });

  testWidgets('tap on a group replaces all filters and reloads once', (
    tester,
  ) async {
    await show(tester, [album()]);
    loads.clear();

    await tester.tap(
      find.descendant(
        of: find.byType(ListGroupHeader),
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();

    expect(tagFilter.albums, ['a1']);
    expect(tagFilter.startDate, date);
    expect(tagFilter.artists, isEmpty);
    expect(textFilter.textFilter, isEmpty);
    expect(selected, 1);
    expect(loads, ['']);
  });

  testWidgets('groups, which can not be filtered, are not tappable', (
    tester,
  ) async {
    await show(tester, [
      Record(checksum: 'c', recordId: 'r1', title: 'T', date: date, album: 'A'),
    ]);

    expect(find.byType(ListGroupHeader), findsOneWidget);
    expect(_tappableHeaders(), findsNothing);
  });

  testWidgets('rows of a group form a block without dividers', (tester) async {
    await show(tester, [
      album(),
      Record(checksum: 'c', recordId: 'r2', title: 'U', date: date, album: 'A'),
    ]);

    expect(find.byType(Divider), findsNothing);
    expect(
      find.ancestor(of: find.text('T'), matching: find.byType(ClipRRect)),
      findsWidgets,
    );
  });

  testWidgets('groups are not tappable without a subfilter', (tester) async {
    await show(tester, [album()], withSubfilter: false);

    expect(_tappableHeaders(), findsNothing);
  });

  testWidgets('shows the announcements fixed below the subfilter', (
    tester,
  ) async {
    final visible = AnnouncementService.getInstance().visible;
    addTearDown(() => visible.value = []);
    visible.value = [
      Announcement(
        notificationId: 'a',
        title: 'Maintenance',
        message: 'Tonight',
        severity: 2,
        updatedAt: date,
      ),
    ];
    await show(tester, [album()]);

    final banner = tester.getRect(find.byType(AnnouncementBanner));
    // the header keeps its bottom padding above the banner
    expect(
      banner.top,
      tester.getRect(find.byType(_TagFilter)).bottom + WkdSpace.s2,
    );
    expect(banner.bottom, lessThan(tester.getRect(find.text('T')).top));
  });

  testWidgets('groups are not tappable while selecting items', (tester) async {
    await show(tester, [
      album(),
    ], action: SelectedItemsAction(const Icon(Symbols.star)));

    await tester.longPress(find.text('T'));
    await tester.pumpAndSettle();

    expect(_tappableHeaders(), findsNothing);
  });

  testWidgets('reloads the list when the reload trigger notifies', (
    tester,
  ) async {
    final trigger = ChangeNotifier();
    addTearDown(trigger.dispose);
    await show(tester, [album()], reloadTrigger: trigger);
    loads.clear();

    trigger.notifyListeners();
    await tester.pumpAndSettle();

    expect(loads, hasLength(1));
  });
}

// group headers, which filter the list on a tap
Finder _tappableHeaders() => find.descendant(
  of: find.byType(ListGroupHeader),
  matching: find.byType(InkWell),
);
