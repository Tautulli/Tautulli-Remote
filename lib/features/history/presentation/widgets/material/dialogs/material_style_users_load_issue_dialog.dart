import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../translations/locale_keys.g.dart';

class MaterialStyleUsersLoadIssueDialog extends StatelessWidget {
  const MaterialStyleUsersLoadIssueDialog({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return AlertDialog(
      title: const Text(LocaleKeys.error_title).tr(),
      content: const Text(LocaleKeys.failed_users_fetch_message).tr(),
      actions: [
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.onSurface,
          ),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(LocaleKeys.close_title).tr(),
        ),
      ],
    );
  }
}
