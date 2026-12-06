import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../../../core/helpers/donate_helpers.dart';
import '../../../../../core/helpers/theme_helper.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_list_section.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_list_section_heading.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_list_tile_external.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_notched_cupertino_list_tile.dart';
import '../../../../../translations/locale_keys.g.dart';

class CupertinoStyleDonateWebGroup extends StatelessWidget {
  const CupertinoStyleDonateWebGroup({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CupertinoStyleListSectionHeading(LocaleKeys.donate_web_title.tr()),
        CupertinoStyleListSection(
          margin: EdgeInsets.zero,
          children: [
            CupertinoStyleNotchedCupertinoListTile(
              leading: const FaIcon(
                FontAwesomeIcons.github,
                color: ThemeHelper.cupertinoListTileIconColor,
                size: 23,
              ),
              titleText: LocaleKeys.donate_github_sponsors_title.tr(),
              subtitleText: LocaleKeys.donate_web_subtitle.tr(),
              trailing: const CupertinoStyleListTileExternal(),
              onTap: () => launchUrlString(
                mode: LaunchMode.externalApplication,
                githubSponsorsUrl,
              ),
            ),
            CupertinoStyleNotchedCupertinoListTile(
              leading: SvgPicture.asset(
                'assets/logos/kofi.svg',
                colorFilter: const ColorFilter.mode(
                  ThemeHelper.cupertinoListTileIconColor,
                  BlendMode.srcIn,
                ),
                width: 23,
              ),
              titleText: 'Ko-fi',
              subtitleText: LocaleKeys.donate_web_subtitle.tr(),
              trailing: const CupertinoStyleListTileExternal(),
              onTap: () => launchUrlString(
                mode: LaunchMode.externalApplication,
                koFiUrl,
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
          child: Text(
            LocaleKeys.no_app_store_fees.tr(),
            style: const TextStyle(
              fontSize: 13,
              color: CupertinoColors.systemGrey2,
            ),
          ),
        ),
      ],
    );
  }
}
