import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/theme/wkd_shape.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Tile of the user at the top of the settings with the avatar showing the
/// initials of the [name], the [name] and the [server].
class ProfileTile extends StatelessWidget {
  /// Name of the user.
  final String name;

  /// Server the app is registered at.
  final String? server;

  /// Called on a tap, e.g. to show the data of the device.
  final VoidCallback? onTap;

  /// Initializes the tile.
  const ProfileTile({super.key, required this.name, this.server, this.onTap});

  /// Returns up to two initials of the [name].
  static String initials(String name) => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part.characters.first.toUpperCase())
      .join();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final letters = initials(name);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: WkdSpace.s4,
          vertical: WkdSpace.s2,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(WkdShape.medium),
        ),
        leading: CircleAvatar(
          radius: WkdSpace.s6,
          child: letters.isEmpty
              ? const Icon(Symbols.person, fill: 1)
              : Text(letters, style: theme.textTheme.titleMedium),
        ),
        title: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium,
        ),
        subtitle: server == null
            ? null
            : Text(server!, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: onTap == null ? null : const Icon(Symbols.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
