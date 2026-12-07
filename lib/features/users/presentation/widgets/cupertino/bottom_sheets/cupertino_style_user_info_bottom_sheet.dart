import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:quiver/strings.dart';

import '../../../../../../core/helpers/theme_helper.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_list_section.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_modal_popup_scaffold.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_notched_cupertino_list_tile.dart';
import '../../../../../../translations/locale_keys.g.dart';
import '../../../../data/models/user_model.dart';

class CupertinoStyleUserInfoBottomSheet extends StatelessWidget {
  final UserModel user;

  const CupertinoStyleUserInfoBottomSheet({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return CupertinoStyleModalPopupScaffold(
      leading: CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: const Text(LocaleKeys.close_title).tr(),
        onPressed: () => Navigator.of(context).pop(),
      ),
      middleText: LocaleKeys.user_info_title.tr(),
      child: CupertinoStyleListSection(
        children: [
          if (isNotBlank(user.username))
            _InfoTile(
              icon: CupertinoIcons.person_fill,
              title: LocaleKeys.username_title.tr(),
              value: user.username!,
            ),
          if (isNotBlank(user.email))
            _InfoTile(
              icon: CupertinoIcons.envelope_fill,
              title: LocaleKeys.email_title.tr(),
              value: user.email!,
            ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return CupertinoStyleNotchedCupertinoListTile(
      sensitive: true,
      leading: Icon(
        icon,
        color: ThemeHelper.cupertinoListTileIconColor,
      ),
      titleText: title,
      subtitleText: value,
      onLongPress: () {
        Clipboard.setData(
          ClipboardData(text: value),
        );
        Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          msg: LocaleKeys.copied_to_clipboard_snackbar_message.tr(),
        );
      },
    );
  }
}
