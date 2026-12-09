import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/helpers/asset_helper.dart';
import '../../../../../core/open_in_plex/open_in_plex.dart';
import '../../../../../dependency_injection.dart' as di;
import '../../../../../translations/locale_keys.g.dart';

class MaterialStyleViewOnPlexButton extends StatelessWidget {
  final String plexIdentifier;
  final int? ratingKey;
  final bool useLegacy;

  const MaterialStyleViewOnPlexButton({
    super.key,
    required this.plexIdentifier,
    required this.ratingKey,
    this.useLegacy = false,
  });

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    final key = ratingKey;
    if (key == null) return const SizedBox.shrink();

    final color = Theme.of(context).colorScheme.onSurface;

    return IconButton(
      tooltip: LocaleKeys.view_on_plex_title.tr(),
      icon: Container(
        width: 20,
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 2),
          borderRadius: BorderRadius.circular(5),
        ),
        child: SvgPicture.asset(
          AssetHelper.mapPlatformToPath('plex'),
          height: 10,
          width: 10,
          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        ),
      ),
      onPressed: () => di.sl<OpenInPlex>().open(
        plexIdentifier: plexIdentifier,
        ratingKey: key,
        useLegacy: useLegacy,
      ),
    );
  }
}
