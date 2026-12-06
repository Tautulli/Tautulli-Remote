import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../../../core/helpers/donate_helpers.dart';
import '../../../../../core/widgets/material/material_style_list_tile.dart';
import '../../../../../core/widgets/material/material_style_list_tile_external.dart';
import '../../../../../core/widgets/material/material_style_list_tile_group.dart';
import '../../../../../translations/locale_keys.g.dart';

class MaterialStyleDonateWebGroup extends StatelessWidget {
  const MaterialStyleDonateWebGroup({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MaterialStyleListTileGroup(
          heading: LocaleKeys.donate_web_title.tr(),
          listTiles: [
            MaterialStyleListTile(
              leading: FaIcon(
                FontAwesomeIcons.github,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              title: LocaleKeys.donate_github_sponsors_title.tr(),
              subtitle: LocaleKeys.donate_web_subtitle.tr(),
              trailing: const MaterialStyleListTileExternal(),
              onTap: () => launchUrlString(
                mode: LaunchMode.externalApplication,
                githubSponsorsUrl,
              ),
            ),
            MaterialStyleListTile(
              leading: SvgPicture.asset(
                'assets/logos/kofi.svg',
                colorFilter: ColorFilter.mode(
                  Theme.of(context).colorScheme.onSurface,
                  BlendMode.srcIn,
                ),
                width: 24,
              ),
              title: 'Ko-fi',
              subtitle: LocaleKeys.donate_web_subtitle.tr(),
              trailing: const MaterialStyleListTileExternal(),
              onTap: () => launchUrlString(
                mode: LaunchMode.externalApplication,
                koFiUrl,
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
          child: Text(
            LocaleKeys.no_app_store_fees.tr(),
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
