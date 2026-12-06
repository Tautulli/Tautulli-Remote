import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../translations/locale_keys.g.dart';
import '../../../pages/material/material_style_server_registration_page.dart';

class MaterialStyleRegisterServerButton extends StatelessWidget {
  const MaterialStyleRegisterServerButton({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
      child: const Text(LocaleKeys.register_a_tautulli_server_title).tr(),
      onPressed: () async {
        await Navigator.of(context).push(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (context) {
              return const MaterialStyleServerRegistrationPage();
            },
          ),
        );
      },
    );
  }
}
