import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/common/check_animation.dart';
import 'package:mml_app/components/common/error_animation.dart';
import 'package:mml_app/components/common/privacy_policy_link.dart';
import 'package:mml_app/components/intro/key_generation_animation.dart';
import 'package:mml_app/components/intro/qr_scanner.dart';
import 'package:mml_app/components/intro/setup_step.dart';
import 'package:mml_app/extensions/common/required_label.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/view_models/client/register.dart';
import 'package:provider/provider.dart';

/// Register screen: the user enters the name, then scans the code of the
/// server. The title and the hint of the step stay on top, the button of a
/// step stays at the bottom and the content scrolls between them.
class RegisterScreen extends StatelessWidget {
  /// Initializes the instance.
  const RegisterScreen({super.key});

  /// Builds the screen.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RegisterViewModel>(
      create: (context) => RegisterViewModel(),
      builder: (context, _) {
        final vm = Provider.of<RegisterViewModel>(context, listen: false);
        return FutureBuilder(
          future: vm.init(context),
          builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
            if (!snapshot.hasData || !snapshot.data!) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            return Consumer<RegisterViewModel>(
              builder: (context, vm, _) =>
                  Scaffold(body: _content(context, vm)),
            );
          },
        );
      },
    );
  }

  // a focused field scrolls up far enough, that the button below the
  // fields stays above the keyboard
  static const EdgeInsets _scrollPadding = EdgeInsets.fromLTRB(
    WkdSpace.s4,
    WkdSpace.s4,
    WkdSpace.s4,
    WkdSpace.s16 * 2 + WkdSpace.s4,
  );

  Widget _content(BuildContext context, RegisterViewModel vm) => SetupStep(
    title: vm.locales.registrationTitle,
    hint: vm.infoMessage,
    backdrop: vm.state == RegistrationState.scan
        ? QrScanner(onDetect: vm.register)
        : null,
    builder: (context, media) => _step(context, vm, media),
  );

  Widget _step(BuildContext context, RegisterViewModel vm, double media) {
    Widget square(Widget child) =>
        SizedBox.square(dimension: media, child: child);
    return switch (vm.state) {
      RegistrationState.rsa => square(const KeyGenerationAnimation()),
      RegistrationState.init => Form(
        key: vm.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              initialValue: vm.firstName,
              decoration: InputDecoration(
                labelText: vm.locales.firstName.required,
              ),
              textCapitalization: TextCapitalization.words,
              scrollPadding: _scrollPadding,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.givenName],
              onSaved: (String? name) => vm.firstName = name!,
              onChanged: (String? name) => vm.firstName = name,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: vm.validateFirstName,
            ),
            const SizedBox(height: WkdSpace.s4),
            TextFormField(
              initialValue: vm.lastName,
              decoration: InputDecoration(
                labelText: vm.locales.lastName.required,
              ),
              textCapitalization: TextCapitalization.words,
              scrollPadding: _scrollPadding,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.familyName],
              onSaved: (String? name) => vm.lastName = name!,
              onChanged: (String? name) => vm.lastName = name,
              onFieldSubmitted: (_) => vm.canSaveName ? vm.saveName() : null,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: vm.validateLastName,
            ),
            const SizedBox(height: WkdSpace.s2),
            const PrivacyPolicyLink(),
            const SizedBox(height: WkdSpace.s4),
            // below the fields, so the keyboard never covers it
            FilledButton(
              onPressed: vm.canSaveName ? vm.saveName : null,
              child: Text(vm.locales.next),
            ),
          ],
        ),
      ),
      RegistrationState.scan => const SizedBox.shrink(),
      RegistrationState.register => const CircularProgressIndicator(),
      RegistrationState.error => square(
        ErrorAnimation(onStop: () async => await vm.retry()),
      ),
      RegistrationState.success => square(
        CheckAnimation(onStop: () async => await vm.afterRegistration()),
      ),
    };
  }
}
