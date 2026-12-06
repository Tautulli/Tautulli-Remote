import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../../../translations/locale_keys.g.dart';

class CupertinoStyleWizardQuitDialog extends StatelessWidget {
  const CupertinoStyleWizardQuitDialog({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return CupertinoAlertDialog(
      title: const Text(LocaleKeys.wizard_quit_dialog_title).tr(),
      actions: [
        CupertinoDialogAction(
          child: const Text(LocaleKeys.cancel_title).tr(),
          onPressed: () => Navigator.of(context).pop(false),
        ),
        CupertinoDialogAction(
          child: const Text(
            LocaleKeys.quit_title,
            style: TextStyle(
              color: CupertinoColors.destructiveRed,
            ),
          ).tr(),
          onPressed: () {
            Navigator.of(context).pop(true);
          },
        ),
      ],
    );
  }
}
