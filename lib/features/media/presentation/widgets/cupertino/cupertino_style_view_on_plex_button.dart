import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../core/helpers/asset_helper.dart';
import '../../../../../core/helpers/theme_helper.dart';
import '../../../../../core/open_in_plex/open_in_plex.dart';
import '../../../../../dependency_injection.dart' as di;
import '../../../../../translations/locale_keys.g.dart';

class CupertinoStyleViewOnPlexButton extends StatelessWidget {
  final String plexIdentifier;
  final int? ratingKey;
  final bool useLegacy;

  const CupertinoStyleViewOnPlexButton({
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

    return CupertinoButton(
      padding: const EdgeInsets.all(8),
      child: SizedBox.square(
        dimension: 24,
        child: Center(
          child: Container(
            width: 17,
            height: 17,
            alignment: Alignment.center,
            decoration: const ShapeDecoration(
              shape: RoundedSuperellipseBorder(
                side: BorderSide(color: ThemeHelper.cupertinoNavigationBarItemColor, width: 1.5),
                borderRadius: BorderRadius.all(Radius.circular(5)),
              ),
            ),
            child: SvgPicture.asset(
              AssetHelper.mapPlatformToPath('plex'),
              height: 8,
              width: 8,
              colorFilter: const ColorFilter.mode(ThemeHelper.cupertinoNavigationBarItemColor, BlendMode.srcIn),
              semanticsLabel: LocaleKeys.view_on_plex_title.tr(),
            ),
          ),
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
