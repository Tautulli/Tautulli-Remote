import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';

import '../../../../../../translations/locale_keys.g.dart';

class CupertinoStyleSecondaryConnectionAddressInfoDialog extends StatelessWidget {
  const CupertinoStyleSecondaryConnectionAddressInfoDialog({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return CupertinoAlertDialog(
      title: const Text(
        LocaleKeys.secondary_connection_address_title,
      ).tr(),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Gap(8),
          const Text(LocaleKeys.secondary_connection_address_explanation_one).tr(),
          const Gap(8),
          const Text(LocaleKeys.secondary_connection_address_explanation_two).tr(),
        ],
      ),
      actions: [
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text(LocaleKeys.close_title).tr(),
        ),
      ],
    );
  }
}
