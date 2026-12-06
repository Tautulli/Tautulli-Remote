import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../../../translations/locale_keys.g.dart';

class CupertinoStyleDeleteDialog extends StatelessWidget {
  final Widget title;

  const CupertinoStyleDeleteDialog({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return CupertinoAlertDialog(
      title: title,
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
          child: const Text(LocaleKeys.delete_title).tr(),
        ),
      ],
    );
  }
}
