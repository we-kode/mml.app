import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/lists/async_content.dart';
import 'package:mml_app/components/filter/filter_app_bar.dart';
import 'package:mml_app/components/common/profile_tile.dart';
import 'package:mml_app/extensions/settings/settings_section.dart';
import 'package:mml_app/theme/wkd_breakpoint.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/types/settings/settings_section.dart';
import 'package:mml_app/view_models/settings/settings.dart';
import 'package:mml_app/views/settings/settings_entries.dart';
import 'package:mml_app/views/settings/settings_section_screen.dart';
import 'package:provider/provider.dart';

/// Settings screen: the profile tile and the sections with a short
/// description, each opening its settings on a page of its own. From the
/// expanded width the settings of the chosen section are shown next to the
/// sections. A search in the [appBar] shows the matching settings of all
/// sections.
class SettingsScreen extends StatefulWidget {
  /// App bar of the screen, whose search filters the settings.
  final FilterAppBar? appBar;

  /// Initializes the instance.
  const SettingsScreen({super.key, this.appBar});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  /// Width of the sections next to the settings (22rem).
  static const double _sectionsWidth = WkdSpace.s4 * 22;

  /// Maximum width of the settings (45rem).
  static const double _entriesWidth = WkdSpace.s4 * 45;

  SettingsSection _selected = SettingsSection.appearance;

  String get _query => widget.appBar?.filter.textFilter ?? '';

  @override
  void initState() {
    super.initState();
    widget.appBar?.filter.addListener(_queryChanged);
  }

  @override
  void dispose() {
    widget.appBar?.filter.removeListener(_queryChanged);
    super.dispose();
  }

  void _queryChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SettingsViewModel>(
      create: (context) => SettingsViewModel(),
      builder: (context, _) {
        final vm = Provider.of<SettingsViewModel>(context, listen: false);
        return AsyncContent<bool>(
          load: () => vm.init(context),
          builder: (context, _) {
            return ListenableBuilder(
              listenable: Listenable.merge([vm, vm.appearance]),
              builder: (context, _) => LayoutBuilder(
                builder: (context, constraints) =>
                    constraints.maxWidth >= WkdBreakpoint.expanded
                    ? _wide(context, vm)
                    : _compact(context, vm),
              ),
            );
          },
        );
      },
    );
  }

  // sections, which offer at least one setting
  List<SettingsSection> _sections(BuildContext context, SettingsViewModel vm) =>
      [
        for (final section in SettingsSection.values)
          if (settingsEntries(context, vm, section).isNotEmpty) section,
      ];

  Widget _compact(BuildContext context, SettingsViewModel vm) {
    return ListView(
      padding: const EdgeInsets.only(bottom: WkdSpace.s4),
      children: [
        ..._head(context, vm),
        if (_query.isEmpty)
          for (final section in _sections(context, vm))
            _sectionTile(
              context,
              vm,
              section,
              onTap: () => SettingsSectionScreen.open(context, vm, section),
            )
        else
          ..._results(context, vm),
      ],
    );
  }

  Widget _wide(BuildContext context, SettingsViewModel vm) {
    final sections = _sections(context, vm);
    if (!sections.contains(_selected)) {
      _selected = sections.first;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: _sectionsWidth,
          child: ListView(
            children: [
              ..._head(context, vm),
              for (final section in sections)
                _sectionTile(
                  context,
                  vm,
                  section,
                  selected: _query.isEmpty && section == _selected,
                  onTap: () {
                    setState(() => _selected = section);
                    widget.appBar?.filter.textFilter = '';
                  },
                ),
            ],
          ),
        ),
        const VerticalDivider(),
        Expanded(
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _entriesWidth),
              child: ListView(
                children: _query.isEmpty
                    ? [
                        for (final entry in settingsEntries(
                          context,
                          vm,
                          _selected,
                        ))
                          entry.tile,
                      ]
                    : _results(context, vm),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // profile tile above the sections
  List<Widget> _head(BuildContext context, SettingsViewModel vm) => [
    Padding(
      padding: const EdgeInsets.fromLTRB(
        WkdSpace.s4,
        WkdSpace.s2,
        WkdSpace.s4,
        WkdSpace.s4,
      ),
      // the server address stays out of sight, the data saved about the
      // device are found in the privacy section
      child: ProfileTile(name: vm.clientName ?? vm.locales.profileUnknown),
    ),
  ];

  Widget _sectionTile(
    BuildContext context,
    SettingsViewModel vm,
    SettingsSection section, {
    required VoidCallback onTap,
    bool selected = false,
  }) => ListTile(
    leading: Icon(section.icon, fill: selected ? 1 : 0),
    title: Text(section.label(vm.locales)),
    subtitle: Text(section.description(vm.locales)),
    trailing: selected ? null : const Icon(Symbols.chevron_right),
    selected: selected,
    onTap: onTap,
  );

  // matching settings of all sections, each below its section
  List<Widget> _results(BuildContext context, SettingsViewModel vm) {
    final query = _query.trim().toLowerCase();
    final theme = Theme.of(context);
    final results = <Widget>[
      for (final section in SettingsSection.values)
        if (settingsEntries(
              context,
              vm,
              section,
            ).where((e) => e.matches(query)).toList()
            case final entries when entries.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              WkdSpace.s4,
              WkdSpace.s4,
              WkdSpace.s4,
              WkdSpace.s1,
            ),
            child: Text(
              section.label(vm.locales),
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          for (final entry in entries) entry.tile,
        ],
    ];
    return results.isNotEmpty
        ? results
        : [
            Padding(
              padding: const EdgeInsets.all(WkdSpace.s8),
              child: Column(
                children: [
                  const Icon(Symbols.search_off, size: WkdSpace.s12),
                  const SizedBox(height: WkdSpace.s2),
                  Text(
                    vm.locales.settingsNoResults,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ];
  }
}
