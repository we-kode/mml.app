import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/intro/intro_stage.dart';
import 'package:mml_app/components/intro/page_dots.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/view_models/client/intro.dart';
import 'package:provider/provider.dart';

/// Intro screen to describe the app for one user: a stage on at most half of
/// the height, which follows the swiping, the swipeable texts below it, skip
/// at the top and back, the page dots and next or start at the bottom.
class IntroScreen extends StatefulWidget {
  /// Initializes the instance.
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  /// Share of the height the stage takes at most.
  static const double _stageShare = 0.5;

  /// Maximum width of the text (35rem).
  static const double _textWidth = WkdSpace.s4 * 35;

  static const Duration _turn = Duration(milliseconds: 600);

  final PageController _controller = PageController();

  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int page) => _controller.animateToPage(
    page,
    duration: _turn,
    curve: Curves.easeInOutCubicEmphasized,
  );

  double get _position =>
      _controller.hasClients && _controller.position.haveDimensions
      ? _controller.page ?? 0
      : 0;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<IntroViewModel>(
      create: (context) => IntroViewModel(),
      builder: (context, _) {
        final vm = Provider.of<IntroViewModel>(context, listen: false);
        return FutureBuilder(
          future: vm.init(context),
          builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
            if (!snapshot.hasData || !snapshot.data!) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final pages = vm.pages;
            return Scaffold(
              body: Stack(
                children: [
                  Positioned.fill(child: _backdrop(context, pages.length)),
                  SafeArea(
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: const EdgeInsets.all(WkdSpace.s2),
                            child: TextButton(
                              onPressed: vm.finish,
                              child: Text(vm.locales.skip),
                            ),
                          ),
                        ),
                        Expanded(child: _pages(context, pages)),
                        _navigation(context, vm, pages.length),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// Returns the soft color in the background, which wanders with the pages.
  Widget _backdrop(BuildContext context, int count) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.7 + 1.4 * _position / (count - 1), -0.6),
            radius: 1.1,
            colors: [
              colors.primaryContainer.withValues(alpha: 0.45),
              colors.surface.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }

  /// Returns the stage and the swipeable texts below it.
  Widget _pages(BuildContext context, List<(String, String)> pages) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stage = min(
          constraints.maxWidth,
          constraints.maxHeight * _stageShare,
        );
        return Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: stage,
              child: IntroStage(controller: _controller),
            ),
            PageView(
              controller: _controller,
              onPageChanged: (page) => setState(() => _page = page),
              children: [
                for (var (index, (title, text)) in pages.indexed)
                  _text(context, index, stage, title, text),
              ],
            ),
          ],
        );
      },
    );
  }

  /// Returns the text of the page [index], which fades while it is swiped;
  /// its text trails the title, so both glide in one after the other.
  Widget _text(
    BuildContext context,
    int index,
    double stage,
    String title,
    String text,
  ) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        WkdSpace.s6,
        stage + WkdSpace.s6,
        WkdSpace.s6,
        WkdSpace.s4,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _textWidth),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final away = _position - index;
              return Opacity(
                opacity: (1 - away.abs() * 1.5).clamp(0.0, 1.0),
                child: Column(
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: WkdSpace.s3),
                    Transform.translate(
                      offset: Offset(-away * WkdSpace.s16 * 2, 0),
                      child: Text(
                        text,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Returns back, the page dots and next, which grows to start on the last
  /// page.
  Widget _navigation(BuildContext context, IntroViewModel vm, int count) {
    final last = _page == count - 1;
    return Padding(
      padding: const EdgeInsets.all(WkdSpace.s4),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: _page == 0
                  ? null
                  : TextButton(
                      onPressed: () => _go(_page - 1),
                      child: Text(vm.locales.introBack),
                    ),
            ),
          ),
          PageDots(
            index: _page,
            count: count,
            color: Theme.of(context).colorScheme.primary,
            semanticsLabel: vm.locales.introPage(_page + 1, count),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: AnimatedSize(
                duration: _turn,
                curve: Curves.easeOutCubic,
                child: last
                    ? FilledButton(
                        onPressed: vm.finish,
                        child: Text(vm.locales.introStart),
                      )
                    : FilledButton.tonal(
                        onPressed: () => _go(_page + 1),
                        child: Text(vm.locales.next),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
