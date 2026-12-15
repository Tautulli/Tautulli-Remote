import 'package:easy_localization/easy_localization.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/widgets/material/material_style_list_tile.dart';
import '../../../../../../core/widgets/material/material_style_list_tile_group.dart';
import '../../../../../../translations/locale_keys.g.dart';
import '../dialogs/material_style_clear_app_image_cache_dialog.dart';
import '../../../../../../core/widgets/material/material_style_fold_aware.dart';

class MaterialStyleOperationsGroup extends StatelessWidget {
  const MaterialStyleOperationsGroup({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialStyleListTileGroup(
      heading: LocaleKeys.operations_title.tr(),
      listTiles: [
        MaterialStyleListTile(
          leading: FaIcon(
            FontAwesomeIcons.eraser,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          title: LocaleKeys.clear_app_image_cache_title.tr(),
          subtitle: LocaleKeys.clear_app_image_cache_subtitle.tr(),
          onTap: () async {
            final bool? cleared = await showMaterialStyleDialog<bool>(
              context: context,
              builder: (context) => const MaterialStyleClearAppImageCacheDialog(),
            );
            if (!context.mounted) return;

            if (cleared == true) {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                    LocaleKeys.clear_app_image_cache_success_snackbar_message,
                  ).tr(),
                ),
              );
            }
          },
        ),
      ],
    );
  }
}
