import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quiver/strings.dart';

import '../../../../../../core/database/data/models/server_model.dart';
import '../../../../../../core/widgets/material/material_style_list_tile.dart';
import '../../../../../../translations/locale_keys.g.dart';
import '../material_style_active_connection_indicator.dart';
import '../bottom_sheets/material_style_server_connection_address_bottom_sheet.dart';

class MaterialStyleServerSecondaryConnectionListTile extends StatelessWidget {
  final ServerModel server;

  const MaterialStyleServerSecondaryConnectionListTile({
    super.key,
    required this.server,
  });

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    final bool inactive = isBlank(server.secondaryConnectionAddress);
    return MaterialStyleListTile(
      inactive: inactive,
      sensitive: true,
      leading: FaIcon(
        FontAwesomeIcons.networkWired,
        color: inactive ? Theme.of(context).colorScheme.onSurfaceVariant : Theme.of(context).colorScheme.onSurface,
      ),
      title: LocaleKeys.secondary_connection_title.tr(),
      subtitle: inactive ? LocaleKeys.not_configured_message.tr() : server.secondaryConnectionAddress,
      trailing: server.primaryActive != true ? const MaterialStyleActiveConnectionIndicator() : null,
      onTap: () {
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          builder: (_) => MaterialStyleServerConnectionAddressBottomSheet(
            primary: false,
            server: server,
          ),
        );
      },
      onLongPress: () {
        if (!inactive) {
          Clipboard.setData(
            ClipboardData(text: server.secondaryConnectionAddress!),
          );
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                LocaleKeys.copied_to_clipboard_snackbar_message,
              ).tr(),
            ),
          );
        }
      },
    );
  }
}
