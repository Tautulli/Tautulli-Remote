import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/widgets/material/material_style_list_tile_group.dart';
import '../../../../../../translations/locale_keys.g.dart';
import '../../../bloc/settings_bloc.dart';
import '../list_tiles/material_style_toggle_settings_list_tile.dart';

class MaterialStyleAccessibilityFontGroup extends StatelessWidget {
  const MaterialStyleAccessibilityFontGroup({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return MaterialStyleListTileGroup(
      heading: LocaleKeys.font_title.tr(),
      listTiles: [
        BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            state as SettingsSuccess;
            final useAtkinsonHyperlegible = state.appSettings.useAtkinsonHyperlegible;

            return MaterialStyleToggleSettingsListTile(
              titleIsTwoLines: true,
              leading: FaIcon(
                FontAwesomeIcons.font,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              title: 'Atkinson Hyperlegible Next',
              value: useAtkinsonHyperlegible,
              onChanged: (value) {
                if (value != null) {
                  context.read<SettingsBloc>().add(
                    SettingsUpdateUseAtkinsonHyperlegible(value),
                  );
                }
              },
            );
          },
        ),
      ],
    );
  }
}
