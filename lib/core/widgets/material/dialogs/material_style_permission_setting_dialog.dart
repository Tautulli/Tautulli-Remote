import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../translations/locale_keys.g.dart';

class MaterialStylePermissionSettingDialog extends StatelessWidget {
  final String title;
  final String content;

  const MaterialStylePermissionSettingDialog({
    super.key,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.onSurface,
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text(LocaleKeys.cancel_title).tr(),
        ),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.onSurface,
          ),
          onPressed: () async {
            await openAppSettings().then(
              (value) {
                if (!context.mounted) return;
                if (value) {
                  Navigator.of(context).pop();
                }
              },
            );
          },
          child: const Text(LocaleKeys.go_to_settings_title).tr(),
        ),
      ],
    );
  }
}
