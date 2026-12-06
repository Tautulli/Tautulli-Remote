import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../translations/locale_keys.g.dart';

class MaterialStyleSecondaryConnectionAddressInfoDialog extends StatelessWidget {
  const MaterialStyleSecondaryConnectionAddressInfoDialog({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return AlertDialog(
      title: const Text(
        LocaleKeys.secondary_connection_address_title,
      ).tr(),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            LocaleKeys.secondary_connection_address_explanation_one,
          ).tr(),
          const Gap(8),
          const Text(
            LocaleKeys.secondary_connection_address_explanation_two,
          ).tr(),
        ],
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.onSurface,
          ),
          child: const Text(LocaleKeys.close_title).tr(),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}
