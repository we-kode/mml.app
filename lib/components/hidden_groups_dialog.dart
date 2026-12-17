import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/client_group.dart';

/// Dialog to choose the groups, whose records and livestreams are shown in
/// the lists. At least one group stays visible. Returns the ids of the hidden
/// groups or null, if the dialog was canceled.
class HiddenGroupsDialog extends StatefulWidget {
  /// Groups of the client.
  final List<ClientGroup> groups;

  /// Ids of the groups hidden when the dialog is opened.
  final List<String> hidden;

  /// Initializes the dialog.
  const HiddenGroupsDialog({
    super.key,
    required this.groups,
    required this.hidden,
  });

  @override
  State<HiddenGroupsDialog> createState() => _HiddenGroupsDialogState();
}

class _HiddenGroupsDialogState extends State<HiddenGroupsDialog> {
  late final Set<String> _hidden = widget.hidden.toSet();

  bool get _anyVisible => widget.groups.any((g) => !_hidden.contains(g.id));

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(locales.visibleGroups),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final group in widget.groups)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(group.name),
                value: !_hidden.contains(group.id),
                onChanged: (visible) => setState(
                  () => visible == true
                      ? _hidden.remove(group.id)
                      : _hidden.add(group.id),
                ),
              ),
            if (!_anyVisible)
              Text(
                locales.hiddenGroupsMinimum,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(locales.cancel),
        ),
        TextButton(
          onPressed: _anyVisible
              ? () => Navigator.pop(context, [
                  for (final group in widget.groups)
                    if (_hidden.contains(group.id)) group.id,
                ])
              : null,
          child: Text(locales.save),
        ),
      ],
    );
  }
}
