import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../translations/locale_keys.g.dart';

class CupertinoStylePermissionSettingDialog extends StatelessWidget {
  final String title;
  final String content;

  const CupertinoStylePermissionSettingDialog({
    super.key,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return CupertinoAlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        CupertinoDialogAction(
          onPressed: () {
            Navigator.of(context).pop(false);
          },
          child: const Text(LocaleKeys.cancel_title).tr(),
        ),
        CupertinoDialogAction(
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
