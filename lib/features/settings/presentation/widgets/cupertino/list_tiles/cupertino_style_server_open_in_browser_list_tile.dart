import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:quiver/strings.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../../../../core/database/data/models/server_model.dart';
import '../../../../../../core/helpers/theme_helper.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_list_tile_external.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_notched_cupertino_list_tile.dart';
import '../../../../../../translations/locale_keys.g.dart';

class CupertinoStyleServerOpenInBrowserListTile extends StatelessWidget {
  final ServerModel server;

  const CupertinoStyleServerOpenInBrowserListTile({
    super.key,
    required this.server,
  });

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return CupertinoStyleNotchedCupertinoListTile(
      titleText: LocaleKeys.open_server_in_browser_title.tr(args: [server.plexName]),
      leading: const Icon(
        CupertinoIcons.macwindow,
        color: ThemeHelper.cupertinoListTileIconColor,
      ),
      trailing: const CupertinoStyleListTileExternal(),
      onTap: () async {
        if (server.primaryActive != false) {
          await launchUrlString(
            mode: LaunchMode.externalApplication,
            server.primaryConnectionAddress,
          );
        } else if (isNotBlank(server.secondaryConnectionAddress)) {
          await launchUrlString(
            mode: LaunchMode.externalApplication,
            server.secondaryConnectionAddress!,
          );
        }
      },
      onLongPress: () async {
        // If a secondary connection address is configured launchUrlString the non active address on a long press
        if (isNotBlank(server.secondaryConnectionAddress)) {
          if (server.primaryActive != false) {
            await launchUrlString(
              mode: LaunchMode.externalApplication,
              server.secondaryConnectionAddress!,
            );
          } else {
            await launchUrlString(
              mode: LaunchMode.externalApplication,
              server.primaryConnectionAddress,
            );
          }
        }
      },
    );
  }
}
