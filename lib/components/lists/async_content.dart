import 'dart:async';

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Content, which is built with the data of [load], like the lists: while it
/// loads, a progress shows after a short moment; if it fails, a message with
/// a button loading it again. It loads once, not on every build, and again
/// when the language changes, so the texts of the loaded view model follow;
/// meanwhile the content stays.
class AsyncContent<T> extends StatefulWidget {
  /// Loads the data of the content.
  final Future<T> Function() load;

  /// Builds the content with the loaded [data].
  final Widget Function(BuildContext context, T data) builder;

  /// Frames the progress and the failure, e.g. in the form, which shows the
  /// content later, so its title and close button are there from the start.
  final Widget Function(BuildContext context, Widget state)? frame;

  /// Initializes the content.
  const AsyncContent({
    super.key,
    required this.load,
    required this.builder,
    this.frame,
  });

  @override
  State<AsyncContent<T>> createState() => _AsyncContentState<T>();
}

class _AsyncContentState<T> extends State<AsyncContent<T>> {
  late Future<T> _future;
  Timer? _delay;
  bool _slow = false;
  Locale? _locale;
  (T,)? _shown;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.maybeLocaleOf(context);
    if (_locale != null && locale != _locale) {
      _future = widget.load();
    }
    _locale = locale;
  }

  @override
  void dispose() {
    _delay?.cancel();
    super.dispose();
  }

  void _start() {
    _shown = null;
    _future = widget.load();
    _slow = false;
    _delay?.cancel();
    _delay = Timer(_progressDelay, () {
      if (mounted) {
        setState(() => _slow = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            !snapshot.hasError) {
          _shown = (snapshot.data as T,);
        }

        final shown = _shown;
        if (shown != null && !snapshot.hasError) {
          return widget.builder(context, shown.$1);
        }

        var state = snapshot.hasError
            ? _error(context)
            : _slow
            ? const Center(child: CircularProgressIndicator())
            : const SizedBox.shrink();
        return widget.frame?.call(context, state) ?? state;
      },
    );
  }

  Widget _error(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var colors = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: WkdSpace.s2,
        children: [
          Icon(Symbols.error, color: colors.error),
          Text(locales.loadFailed, textAlign: TextAlign.center),
          TextButton.icon(
            onPressed: () => setState(_start),
            icon: const Icon(Symbols.refresh),
            label: Text(locales.reload),
          ),
        ],
      ),
    );
  }
}

/// Time until the progress of the loading shows, so fast loads do not flash.
const Duration _progressDelay = Duration(milliseconds: 300);
