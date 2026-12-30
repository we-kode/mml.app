import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/arguments/navigation_arguments.dart';
import 'package:mml_app/components/filter/filter_app_bar.dart';
import 'package:mml_app/components/common/wkd_switch_tile.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/client/client_group.dart';
import 'package:mml_app/models/common/filter.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/view_models/settings/settings.dart';

/// Page of the settings to choose the groups, whose records and livestreams
/// are shown in the lists. A switch takes effect at once, and at least one
/// group stays visible. The search of the app bar filters the groups.
class HiddenGroupsScreen extends StatefulWidget {
  /// Groups of the client.
  final List<ClientGroup> groups;

  /// Ids of the hidden groups.
  final List<String> hidden;

  /// Called with the ids of the hidden groups, when a switch changes.
  final ValueChanged<List<String>> onChanged;

  /// Filter with the text of the search, which shows the matching groups.
  final Filter? filter;

  /// Initializes the page.
  const HiddenGroupsScreen({
    super.key,
    required this.groups,
    required this.hidden,
    required this.onChanged,
    this.filter,
  });

  /// Opens the page with the groups of the [vm] in the navigator of the
  /// [context], with a back button and a search in the app bar.
  static Future<void> open(BuildContext context, SettingsViewModel vm) {
    final bar = FilterAppBar(
      title: vm.locales.visibleGroups,
      titleOf: (locales) => locales.visibleGroups,
      enableBack: true,
      enableFilter: true,
    );
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: RouteSettings(
          name: '${SettingsViewModel.route}/groups',
          arguments: NavigationArguments(bar),
        ),
        builder: (_) => ListenableBuilder(
          listenable: vm,
          builder: (_, _) => HiddenGroupsScreen(
            groups: vm.groups,
            hidden: vm.hiddenGroups,
            onChanged: vm.setHiddenGroups,
            filter: bar.filter,
          ),
        ),
      ),
    );
  }

  @override
  State<HiddenGroupsScreen> createState() => _HiddenGroupsScreenState();
}

class _HiddenGroupsScreenState extends State<HiddenGroupsScreen> {
  @override
  void initState() {
    super.initState();
    widget.filter?.addListener(_searchChanged);
  }

  @override
  void didUpdateWidget(HiddenGroupsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filter != widget.filter) {
      oldWidget.filter?.removeListener(_searchChanged);
      widget.filter?.addListener(_searchChanged);
    }
  }

  @override
  void dispose() {
    widget.filter?.removeListener(_searchChanged);
    super.dispose();
  }

  void _searchChanged() => setState(() {});

  void _toggle(ClientGroup group, bool visible) {
    final hidden = {...widget.hidden};
    visible ? hidden.remove(group.id) : hidden.add(group.id);
    widget.onChanged([
      for (final g in widget.groups)
        if (hidden.contains(g.id)) g.id,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final query = widget.filter?.textFilter?.trim().toLowerCase() ?? '';
    final visible = widget.groups.where((g) => !widget.hidden.contains(g.id));
    final matching = widget.groups.where(
      (g) => g.name.toLowerCase().contains(query),
    );

    if (matching.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(WkdSpace.s8),
        child: Column(
          children: [
            const Icon(Symbols.search_off, size: WkdSpace.s12),
            const SizedBox(height: WkdSpace.s2),
            Text(
              locales.settingsNoResults,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      );
    }

    return ListView(
      children: [
        for (final group in matching)
          if (!widget.hidden.contains(group.id) && visible.length == 1)
            // the last visible group can not be hidden
            WkdSwitchTile(
              title: Text(group.name),
              subtitle: Text(locales.hiddenGroupsMinimum),
              value: true,
              onChanged: null,
            )
          else
            WkdSwitchTile(
              title: Text(group.name),
              value: !widget.hidden.contains(group.id),
              onChanged: (value) => _toggle(group, value),
            ),
      ],
    );
  }
}
