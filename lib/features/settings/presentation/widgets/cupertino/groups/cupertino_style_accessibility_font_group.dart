import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../../../core/helpers/theme_helper.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_list_section.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_notched_cupertino_list_tile.dart';
import '../../../../../../translations/locale_keys.g.dart';
import '../../../bloc/settings_bloc.dart';

class CupertinoStyleAccessibilityFontGroup extends StatelessWidget {
  final bool isWizard;

  const CupertinoStyleAccessibilityFontGroup({
    super.key,
    this.isWizard = false,
  });

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return CupertinoStyleListSection(
      margin: isWizard ? const EdgeInsets.only(bottom: 10) : null,
      headerText: isWizard ? null : LocaleKeys.font_title.tr(),
      children: [
        BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            state as SettingsSuccess;
            final useAtkinsonHyperlegible = state.appSettings.useAtkinsonHyperlegible;

            return CupertinoStyleNotchedCupertinoListTile(
              leading: const FaIcon(
                FontAwesomeIcons.font,
                color: ThemeHelper.cupertinoListTileIconColor,
                size: 23,
              ),
              trailing: CupertinoSwitch(
                value: useAtkinsonHyperlegible,
                onChanged: (value) {
                  context.read<SettingsBloc>().add(
                    SettingsUpdateUseAtkinsonHyperlegible(value),
                  );
                },
              ),
              titleText: 'Atkinson Hyperlegible Next',
            );
          },
        ),
      ],
    );
  }
}
