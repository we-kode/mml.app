import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/dialogs/announcement_banner.dart';
import 'package:mml_app/components/dialogs/announcement_sheet.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/announcements/announcement.dart';
import 'package:mml_app/models/announcements/announcement_severity.dart';
import 'package:mml_app/services/announcements/announcements.dart';
import 'package:mml_app/services/common/messenger.dart';

void main() {
  final visible = AnnouncementService.getInstance().visible;
  final maintenance = Announcement(
    notificationId: 'a',
    title: 'Maintenance',
    message: 'Tonight',
    severity: AnnouncementSeverity.maintenance,
    updatedAt: DateTime.utc(2026, 11, 2),
  );
  final important = Announcement(
    notificationId: 'b',
    title: 'Important',
    message: List.filled(80, 'Very long text.').join(' '),
    severity: AnnouncementSeverity.important,
    updatedAt: DateTime.utc(2026, 11, 2),
  );

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));
  tearDown(() => visible.value = []);

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        scaffoldMessengerKey: MessengerService.getInstance().snackbarKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const Scaffold(body: Column(children: [AnnouncementBanner()])),
      ),
    );
    await tester.pumpAndSettle();
  }

  Color background(WidgetTester tester, String title) {
    return tester
        .widget<Material>(
          find
              .ancestor(of: find.text(title), matching: find.byType(Material))
              .first,
        )
        .color!;
  }

  testWidgets('takes no space without announcements', (tester) async {
    await pump(tester);

    expect(find.byType(PageView), findsNothing);
  });

  testWidgets('swipes between announcements colored by severity', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    visible.value = [maintenance, important];
    await pump(tester);
    final scheme = Theme.of(tester.element(find.byType(PageView))).colorScheme;

    expect(find.bySemanticsLabel(RegExp('1 of 2')), findsOneWidget);
    expect(background(tester, 'Maintenance'), scheme.tertiaryContainer);

    await tester.drag(find.byType(PageView), const Offset(-600, 0));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel(RegExp('2 of 2')), findsOneWidget);
    semantics.dispose();
    expect(background(tester, 'Important'), scheme.errorContainer);
  });

  testWidgets('keeps a fixed height and offers the full text', (tester) async {
    visible.value = [maintenance];
    await pump(tester);
    final shortHeight = tester.getSize(find.byType(PageView)).height;
    expect(find.text('More'), findsNothing);

    visible.value = [important];
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(PageView)).height, shortHeight);
    expect(find.text('More'), findsOneWidget);

    await tester.tap(find.text('Important'));
    await tester.pumpAndSettle();

    expect(find.byType(AnnouncementSheet), findsOneWidget);
    expect(find.byType(SelectableText), findsOneWidget);
  });

  testWidgets('places the close button beside the title and more below', (
    tester,
  ) async {
    visible.value = [important];
    await pump(tester);

    final title = tester.getRect(find.text('Important'));
    final close = tester.getRect(find.byTooltip('Hide announcement'));
    expect(close.center.dy, closeTo(title.center.dy, 1));
    expect(close.left, greaterThan(title.right));
    expect(
      tester.getRect(find.text('More')).top,
      greaterThanOrEqualTo(tester.getRect(find.text(important.message)).bottom),
    );
    final card = tester.getRect(
      find
          .ancestor(of: find.text('Important'), matching: find.byType(Material))
          .first,
    );
    final width = tester.getSize(find.byType(Scaffold)).width;
    expect(card.left, WkdSpace.s3);
    expect(card.right, width - WkdSpace.s3);
  });

  testWidgets('shows several announcements in the sheet page by page', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    AnnouncementSheet.show(tester.element(find.byType(AnnouncementBanner)), [
      maintenance,
      important,
    ]);
    await tester.pumpAndSettle();

    expect(find.text('Maintenance'), findsOneWidget);
    expect(find.text('Important'), findsNothing);
    expect(
      tester
          .getSize(
            find.descendant(
              of: find.byType(AnnouncementSheet),
              matching: find.byType(PageView),
            ),
          )
          .height,
      lessThan(150),
    );
    expect(find.bySemanticsLabel(RegExp('1 of 2')), findsOneWidget);

    await tester.drag(
      find.descendant(
        of: find.byType(AnnouncementSheet),
        matching: find.byType(PageView),
      ),
      const Offset(-600, 0),
    );
    await tester.pumpAndSettle();

    expect(find.text('Important'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('2 of 2')), findsOneWidget);
    final pages = find.descendant(
      of: find.byType(AnnouncementSheet),
      matching: find.byType(PageView),
    );
    final screen = tester.getSize(find.byType(Scaffold)).height;
    expect(tester.getSize(pages).height, closeTo(screen * 0.6, 1));
    semantics.dispose();
  });

  testWidgets('hides an announcement and offers to undo it', (tester) async {
    visible.value = [maintenance];
    await pump(tester);

    await tester.tap(find.byTooltip('Hide announcement'));
    await tester.pumpAndSettle();

    expect(find.text('Announcement hidden.'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    expect(
      await AnnouncementService.getInstance().notDismissed([maintenance]),
      isEmpty,
    );
  });

  testWidgets('shows the previous page when the last one is hidden', (
    tester,
  ) async {
    visible.value = [maintenance, important];
    await pump(tester);
    await tester.drag(find.byType(PageView), const Offset(-600, 0));
    await tester.pumpAndSettle();

    visible.value = [maintenance];
    await tester.pumpAndSettle();

    expect(find.text('Maintenance'), findsOneWidget);
  });
}
