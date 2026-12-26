import 'dart:math';

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/theme/wkd_shape.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/components/dialogs/announcement_sheet.dart';
import 'package:mml_app/components/intro/page_dots.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/announcement.dart';
import 'package:mml_app/models/announcement_severity.dart';
import 'package:mml_app/services/announcements.dart';
import 'package:mml_app/services/messenger.dart';

/// Banner with a fixed height and the width of the list content showing the
/// visible announcements. The user swipes between several announcements, taps
/// one to read the full text and hides it with the close button.
class AnnouncementBanner extends StatefulWidget {
  /// Initializes the banner.
  const AnnouncementBanner({super.key});

  @override
  State<AnnouncementBanner> createState() => _AnnouncementBannerState();
}

class _AnnouncementBannerState extends State<AnnouncementBanner> {
  static const double _padding = WkdSpace.s3;
  static const double _iconGap = WkdSpace.s3;
  static const int _messageLines = 2;

  final AnnouncementService _service = AnnouncementService.getInstance();
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<Announcement>>(
      valueListenable: _service.visible,
      builder: (context, announcements, _) {
        if (announcements.isEmpty) {
          return const SizedBox.shrink();
        }

        _keepPageInRange(announcements.length);
        return Padding(
          padding: const EdgeInsets.only(top: _padding),
          child: SizedBox(
            height: _height(context),
            child: PageView.builder(
              controller: _controller,
              itemCount: announcements.length,
              onPageChanged: (page) => _page = page,
              itemBuilder: (context, index) =>
                  _card(announcements[index], index, announcements.length),
            ),
          ),
        );
      },
    );
  }

  void _keepPageInRange(int count) {
    var page = min(_page, count - 1);
    if (page == _page) {
      return;
    }

    _page = page;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_controller.hasClients) {
        _controller.jumpToPage(page);
      }
    });
  }

  double _height(BuildContext context) {
    var textTheme = Theme.of(context).textTheme;
    var scaler = MediaQuery.textScalerOf(context);
    double line(TextStyle? style) =>
        scaler.scale(style?.fontSize ?? 14) * (style?.height ?? 1.43);
    return max(line(textTheme.titleSmall), kMinInteractiveDimension) +
        _messageLines * line(textTheme.bodyMedium) +
        max(line(textTheme.labelMedium), PageDots.size) +
        _padding;
  }

  Widget _card(Announcement announcement, int index, int count) {
    var theme = Theme.of(context);
    var locales = AppLocalizations.of(context)!;
    var (background, foreground) = AnnouncementSeverity.colors(
      announcement.severity,
      theme.colorScheme,
    );
    var titleStyle = theme.textTheme.titleSmall?.copyWith(
      color: foreground,
      fontWeight: FontWeight.bold,
    );
    var messageStyle = theme.textTheme.bodyMedium?.copyWith(color: foreground);
    var iconSize = IconTheme.of(context).size ?? 24;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _padding),
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(WkdShape.medium),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => AnnouncementSheet.show(context, [announcement]),
          child: Padding(
            padding: const EdgeInsets.only(left: _padding, bottom: _padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      AnnouncementSeverity.icon(announcement.severity),
                      color: foreground,
                    ),
                    const SizedBox(width: _iconGap),
                    Expanded(
                      child: Text(
                        announcement.title,
                        style: titleStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Symbols.close),
                      color: foreground,
                      tooltip: locales.hideAnnouncement,
                      onPressed: () => _dismiss(announcement),
                    ),
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: iconSize + _iconGap,
                      right: _padding,
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            announcement.message,
                            style: messageStyle,
                            maxLines: _messageLines,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Spacer(),
                          _footer(
                            index,
                            count,
                            foreground,
                            _isTruncated(
                              announcement.message,
                              messageStyle,
                              constraints.maxWidth,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _footer(int index, int count, Color foreground, bool truncated) {
    var locales = AppLocalizations.of(context)!;
    var labelStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: foreground,
      decoration: TextDecoration.underline,
      decorationColor: foreground,
    );
    return Stack(
      alignment: Alignment.center,
      children: [
        if (count > 1)
          PageDots(
            index: index,
            count: count,
            color: foreground,
            semanticsLabel: locales.announcementPosition(index + 1, count),
          ),
        if (truncated)
          Align(
            alignment: Alignment.centerRight,
            child: Text(locales.more, style: labelStyle),
          ),
      ],
    );
  }

  bool _isTruncated(String text, TextStyle? style, double width) {
    var painter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: _messageLines,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: width);
    var truncated = painter.didExceedMaxLines;
    painter.dispose();
    return truncated;
  }

  Future<void> _dismiss(Announcement announcement) async {
    var locales = AppLocalizations.of(context)!;
    await _service.dismiss(announcement);
    MessengerService.getInstance().showMessage(
      locales.announcementHidden,
      action: SnackBarAction(
        label: locales.undo,
        onPressed: () => _service.restore(announcement),
      ),
    );
  }
}
