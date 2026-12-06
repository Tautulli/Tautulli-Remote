import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

class MaterialStyleWizardExitButton extends StatelessWidget {
  const MaterialStyleWizardExitButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: 'exit',
      backgroundColor: Theme.of(context).colorScheme.errorContainer,
      foregroundColor: Theme.of(context).colorScheme.onErrorContainer,
      child: const FaIcon(FontAwesomeIcons.xmark),
      onPressed: () async {
        Navigator.of(context).maybePop();
      },
    );
  }
}
