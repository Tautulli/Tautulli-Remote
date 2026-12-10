import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/material/material_style_page_body.dart';
import '../../../../../translations/locale_keys.g.dart';
import '../../widgets/material/groups/material_style_accessibility_font_group.dart';
import '../../widgets/material/groups/material_style_accessibility_theme_group.dart';
import '../../widgets/material/groups/material_style_accessibility_visuals_group.dart';

class MaterialStyleAccessibilityPage extends StatelessWidget {
  const MaterialStyleAccessibilityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialStyleAccessibilityView();
  }
}

class MaterialStyleAccessibilityView extends StatelessWidget {
  const MaterialStyleAccessibilityView({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return Scaffold(
      appBar: AppBar(
        forceMaterialTransparency: true,
        title: const Text(LocaleKeys.accessibility_title).tr(),
      ),
      body: MaterialStylePageBody(
        child: ListView(
          padding: EdgeInsets.fromLTRB(8, 8, 8, 8 + MediaQuery.paddingOf(context).bottom),
          children: const [
            MaterialStyleAccessibilityFontGroup(),
            Gap(8),
            MaterialStyleAccessibilityThemeGroup(),
            Gap(8),
            MaterialStyleAccessibilityVisualsGroup(),
          ],
        ),
      ),
    );
  }
}
