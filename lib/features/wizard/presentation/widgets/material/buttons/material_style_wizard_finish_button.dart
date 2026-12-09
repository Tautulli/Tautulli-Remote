import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../push/presentation/bloc/push_privacy_bloc.dart';
import '../../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../bloc/wizard_bloc.dart';

class MaterialStyleWizardFinishButton extends StatelessWidget {
  const MaterialStyleWizardFinishButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WizardBloc, WizardState>(
      builder: (context, state) {
        state as WizardInitial;

        return FloatingActionButton(
          heroTag: null,
          backgroundColor: Colors.green[700],
          foregroundColor: Theme.of(context).colorScheme.onSurface,
          child: const FaIcon(
            FontAwesomeIcons.check,
          ),
          onPressed: () {
            final settingsBloc = context.read<SettingsBloc>();

            settingsBloc.add(const SettingsUpdateWizardComplete(true));

            if (state.notificationsAllowed) {
              context.read<PushPrivacyBloc>().add(
                PushPrivacyGrant(),
              );
            }

            Navigator.of(context).pushNamedAndRemoveUntil('/activity', (route) => false);
          },
        );
      },
    );
  }
}
