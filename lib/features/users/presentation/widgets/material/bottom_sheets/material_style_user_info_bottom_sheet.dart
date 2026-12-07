import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quiver/strings.dart';

import '../../../../../../core/widgets/material/material_style_bottom_sheet_scaffold.dart';
import '../../../../../../core/widgets/material/material_style_list_tile.dart';
import '../../../../../../core/widgets/material/material_style_list_tile_group.dart';
import '../../../../../../translations/locale_keys.g.dart';
import '../../../../data/models/user_model.dart';

class MaterialStyleUserInfoBottomSheet extends StatelessWidget {
  final UserModel user;

  const MaterialStyleUserInfoBottomSheet({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return MaterialStyleBottomSheetScaffold(
      title: LocaleKeys.user_info_title.tr(),
      child: MaterialStyleListTileGroup(
        listTiles: [
          if (isNotBlank(user.username))
            _InfoTile(
              icon: FontAwesomeIcons.solidUser,
              title: LocaleKeys.username_title.tr(),
              value: user.username!,
            ),
          if (isNotBlank(user.email))
            _InfoTile(
              icon: FontAwesomeIcons.solidEnvelope,
              title: LocaleKeys.email_title.tr(),
              value: user.email!,
            ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final FaIconData icon;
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
    return MaterialStyleListTile(
      sensitive: true,
      leading: FaIcon(
        icon,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      title: title,
      subtitle: value,
      onLongPress: () {
        Clipboard.setData(
          ClipboardData(text: value),
        );
        // A snack bar would be hidden behind the bottom sheet.
        Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          msg: LocaleKeys.copied_to_clipboard_snackbar_message.tr(),
        );
      },
    );
  }
}
