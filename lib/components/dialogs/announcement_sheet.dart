import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/components/common/measure_size.dart';
import 'package:mml_app/components/intro/page_dots.dart';
import 'package:mml_app/components/common/vertical_spacer.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/announcements/announcement.dart';
import 'package:mml_app/models/announcements/announcement_severity.dart';

/// Bottom sheet showing the full text of [announcements], one announcement
/// per page.
class AnnouncementSheet extends StatefulWidget {
  /// The announcements to show.
  final List<Announcement> announcements;

  /// Initializes the sheet.
  const AnnouncementSheet({super.key, required this.announcements});

  /// Shows the [announcements] in a bottom sheet.
  static Future<void> show(
    BuildContext context,
    List<Announcement> announcements,
  ) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => AnnouncementSheet(announcements: announcements),
    );
  }

  @override
  State<AnnouncementSheet> createState() => _AnnouncementSheetState();
}

class _AnnouncementSheetState extends State<AnnouncementSheet> {
  static const EdgeInsets _padding = EdgeInsets.symmetric(
    horizontal: WkdSpace.s6,
  );

  int _page = 0;
  final Map<int, double> _heights = {};

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var count = widget.announcements.length;
    if (count == 0) {
      return Padding(
        padding: _padding.copyWith(bottom: 24),
        child: Text(locales.noAnnouncements),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: WkdSpace.s6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: min(
              _heights[_page] ?? 0,
              MediaQuery.sizeOf(context).height * 0.6,
            ),
            child: PageView.builder(
              itemCount: count,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (context, index) => SingleChildScrollView(
                padding: _padding,
                child: MeasureSize(
                  onHeight: (height) => _setHeight(index, height),
                  child: _announcement(widget.announcements[index]),
                ),
              ),
            ),
          ),
          if (count > 1) ...[
            verticalSpacer,
            PageDots(
              index: _page,
              count: count,
              color: Theme.of(context).colorScheme.primary,
              semanticsLabel: locales.announcementPosition(_page + 1, count),
            ),
          ],
        ],
      ),
    );
  }

  void _setHeight(int index, double height) {
    if (mounted && _heights[index] != height) {
      setState(() => _heights[index] = height);
    }
  }

  Widget _announcement(Announcement announcement) {
    var theme = Theme.of(context);
    var (background, foreground) = AnnouncementSeverity.colors(
      announcement.severity,
      theme.colorScheme,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CircleAvatar(
              backgroundColor: background,
              child: Icon(
                AnnouncementSeverity.icon(announcement.severity),
                color: foreground,
              ),
            ),
            const SizedBox(width: WkdSpace.s4),
            Expanded(
              child: Text(
                announcement.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        verticalSpacer,
        SelectableText(announcement.message),
      ],
    );
  }
}
