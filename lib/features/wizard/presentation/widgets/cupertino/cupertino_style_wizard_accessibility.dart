import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';

import '../../../../../core/widgets/cupertino/cupertino_style_list_section_heading.dart';
import '../../../../../translations/locale_keys.g.dart';
import '../../../../settings/presentation/widgets/cupertino/groups/cupertino_style_accessibility_font_group.dart';
import '../../../../settings/presentation/widgets/cupertino/groups/cupertino_style_accessibility_theme_group.dart';
import '../../../../settings/presentation/widgets/cupertino/groups/cupertino_style_accessibility_visuals_group.dart';

class CupertinoStyleWizardAccessibility extends StatelessWidget {
  const CupertinoStyleWizardAccessibility({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return Column(
      children: [
        const Text(
          LocaleKeys.accessibility_title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
          ),
        ).tr(),
        const Gap(8),
        const Text(
          LocaleKeys.wizard_accessibility_text_1,
          textAlign: TextAlign.center,
        ).tr(),
        const Gap(8),
        const Text(
          LocaleKeys.wizard_accessibility_text_2,
          textAlign: TextAlign.center,
        ).tr(),
        CupertinoStyleListSectionHeading(LocaleKeys.font_title.tr()),
        const CupertinoStyleAccessibilityFontGroup(isWizard: true),
        CupertinoStyleListSectionHeading(LocaleKeys.theme_title.tr()),
        const CupertinoStyleAccessibilityThemeGroup(isWizard: true),
        CupertinoStyleListSectionHeading(LocaleKeys.visuals_title.tr()),
        const CupertinoStyleAccessibilityVisualsGroup(isWizard: true),
        //TODO: Add an example card to show effect of disabling backgrounds
      ],
    );
  }
}
