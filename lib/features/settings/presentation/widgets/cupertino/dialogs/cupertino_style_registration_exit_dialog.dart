import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../../../translations/locale_keys.g.dart';

class CupertinoStyleRegistrationExitDialog extends StatelessWidget {
  const CupertinoStyleRegistrationExitDialog({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return CupertinoAlertDialog(
      title: const Text(LocaleKeys.server_registration_exit_dialog_title).tr(),
      content: const Text(LocaleKeys.server_registration_exit_dialog_content).tr(),
      actions: [
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: () {
            Navigator.of(context).pop(false);
          },
          child: const Text(LocaleKeys.cancel_title).tr(),
        ),
        CupertinoDialogAction(
          isDestructiveAction: true,
          onPressed: () {
            Navigator.of(context).pop(true);
          },
          child: const Text(LocaleKeys.discard_title).tr(),
        ),
      ],
    );
  }
}
