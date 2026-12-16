import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../../../../../core/helpers/demo_data_helper.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_notched_cupertino_list_tile.dart';
import '../../../../../../translations/locale_keys.g.dart';

class CupertinoStyleServerDeviceTokenListTile extends StatelessWidget {
  final String deviceToken;

  const CupertinoStyleServerDeviceTokenListTile({
    super.key,
    required this.deviceToken,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoStyleNotchedCupertinoListTile(
      inactive: true,
      sensitive: true,
      titleText: LocaleKeys.device_token_title.tr(),
      subtitleText: secretDisplayValue(deviceToken),
      leading: const Icon(
        CupertinoIcons.grid_circle_fill,
        color: CupertinoColors.inactiveGray,
      ),
      onTap: () {
        Fluttertoast.showToast(
          toastLength: Toast.LENGTH_LONG,
          msg: LocaleKeys.device_token_edit_snackbar_message.tr(),
        );
      },
      onLongPress: () {
        Clipboard.setData(
          ClipboardData(text: deviceToken),
        );
        Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          msg: LocaleKeys.copied_to_clipboard_snackbar_message.tr(),
        );
      },
    );
  }
}
