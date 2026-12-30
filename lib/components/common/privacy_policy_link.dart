import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/constants/app_config.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/services/common/links.dart';

/// Button, which opens the privacy policy. It is hidden without a policy.
class PrivacyPolicyLink extends StatelessWidget {
  /// Url of the privacy policy.
  final String url;

  /// Initializes the button.
  const PrivacyPolicyLink({super.key, this.url = AppConfig.privacyUrl});

  @override
  Widget build(BuildContext context) => url.isEmpty
      ? const SizedBox.shrink()
      : TextButton.icon(
          onPressed: () => LinkService.getInstance().openPage(url),
          icon: const Icon(Symbols.open_in_new),
          label: Text(AppLocalizations.of(context)!.privacyPolicy),
        );
}
