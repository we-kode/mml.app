import 'package:material_ui/material_ui.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/components/lists/async_content.dart';
import 'package:mml_app/view_models/settings/log.dart';
import 'package:provider/provider.dart';

/// License detail screen.
class LogScreen extends StatelessWidget {
  /// The flename to show the content.
  final String filename;

  /// Initializes the instance.
  const LogScreen({super.key, required this.filename});

  /// Builds the screen.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LogViewModel>(
      create: (context) => LogViewModel(),
      builder: (context, _) {
        var vm = Provider.of<LogViewModel>(context, listen: false);

        return AsyncContent<bool>(
          load: () => vm.init(context, filename),
          builder: (context, _) {
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(WkdSpace.s4),
                child: SelectableText(vm.content ?? ''),
              ),
            );
          },
        );
      },
    );
  }
}
