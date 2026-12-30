import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/common/check_animation.dart';
import 'package:mml_app/components/common/error_animation.dart';
import 'package:mml_app/view_models/client/server_connection.dart';
import 'package:mml_app/components/lists/async_content.dart';
import 'package:mml_app/components/intro/qr_scanner.dart';
import 'package:mml_app/components/intro/setup_step.dart';
import 'package:provider/provider.dart';

/// Update server connection screen.
class ServerConnectionScreen extends StatelessWidget {
  /// Initializes the instance.
  const ServerConnectionScreen({super.key});

  /// Builds the screen.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ChangeNotifierProvider<ServerConnectionViewModel>(
        create: (context) => ServerConnectionViewModel(),
        builder: (context, _) {
          var vm = Provider.of<ServerConnectionViewModel>(
            context,
            listen: false,
          );

          return AsyncContent<bool>(
            load: () => vm.init(context),
            builder: (context, ready) => !ready
                ? const Center(child: CircularProgressIndicator())
                : Consumer<ServerConnectionViewModel>(
                    builder: (context, vm, _) => SetupStep(
                      title: vm.locales.updateConnectionSettingsTitle,
                      hint: vm.infoMessage,
                      backdrop: vm.state == UpdateState.scan
                          ? QrScanner(onDetect: vm.updateConnectionSettings)
                          : null,
                      builder: (context, media) {
                        Widget square(Widget child) =>
                            SizedBox.square(dimension: media, child: child);
                        return switch (vm.state) {
                          UpdateState.scan => const SizedBox.shrink(),
                          UpdateState.update =>
                            const CircularProgressIndicator(),
                          UpdateState.error => square(
                            ErrorAnimation(
                              onStop: () async => vm.state = UpdateState.scan,
                            ),
                          ),
                          UpdateState.success => square(
                            CheckAnimation(
                              onStop: () async =>
                                  await vm.afterConnectionUpdate(),
                            ),
                          ),
                        };
                      },
                    ),
                  ),
          );
        },
      ),
    );
  }
}
