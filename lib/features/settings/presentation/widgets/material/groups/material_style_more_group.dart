import 'package:easy_localization/easy_localization.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart' hide showAboutDialog;
import 'package:url_launcher/url_launcher_string.dart';

import '../../../../../../core/helpers/legal_links_helper.dart';
import '../../../../../../core/package_information/package_information.dart';
import '../../../../../../dependency_injection.dart' as di;
import '../../../../../../core/overrides/material/about_dialog_override.dart';
import '../../../../../../core/widgets/material/material_style_list_tile.dart';
import '../../../../../../core/widgets/material/material_style_list_tile_chevron.dart';
import '../../../../../../core/widgets/material/material_style_list_tile_external.dart';
import '../../../../../../core/widgets/material/material_style_list_tile_group.dart';
import '../../../../../../translations/locale_keys.g.dart';
import '../../../pages/material/material_style_data_dump_page.dart';

class MaterialStyleMoreGroup extends StatelessWidget {
  const MaterialStyleMoreGroup({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return MaterialStyleListTileGroup(
      heading: LocaleKeys.more_title.tr(),
      listTiles: [
        MaterialStyleListTile(
          leading: FaIcon(
            FontAwesomeIcons.solidBell,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          title: LocaleKeys.notifications_data_privacy_title.tr(),
          trailing: const MaterialStyleListTileChevron(),
          onTap: () {
            Navigator.of(context).pushNamed('/notifications_privacy');
          },
        ),
        MaterialStyleListTile(
          leading: FaIcon(
            FontAwesomeIcons.clipboardList,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          title: LocaleKeys.changelog_title.tr(),
          trailing: const MaterialStyleListTileChevron(),
          onTap: () {
            Navigator.of(context).pushNamed('/changelog');
          },
        ),
        MaterialStyleListTile(
          leading: FaIcon(
            FontAwesomeIcons.globe,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          title: LocaleKeys.help_translate_title.tr(),
          trailing: const MaterialStyleListTileChevron(),
          onTap: () {
            Navigator.of(context).pushNamed('/help_translate');
          },
        ),
        MaterialStyleListTile(
          leading: FaIcon(
            FontAwesomeIcons.faucet,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          title: LocaleKeys.data_dump_title.tr(),
          trailing: const MaterialStyleListTileChevron(),
          onTap: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(
                fullscreenDialog: true,
                builder: (context) => const MaterialStyleDataDumpPage(),
              ),
            );
          },
        ),
        MaterialStyleListTile(
          leading: FaIcon(
            FontAwesomeIcons.fileInvoice,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          title: LocaleKeys.terms_of_use_title.tr(),
          trailing: const MaterialStyleListTileExternal(),
          onTap: () async {
            await launchUrlString(
              mode: LaunchMode.externalApplication,
              termsOfUseUrl,
            );
          },
        ),
        MaterialStyleListTile(
          leading: FaIcon(
            FontAwesomeIcons.fileInvoice,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          title: LocaleKeys.privacy_policy_title.tr(),
          trailing: const MaterialStyleListTileExternal(),
          onTap: () async {
            await launchUrlString(
              mode: LaunchMode.externalApplication,
              privacyPolicyUrl,
            );
          },
        ),
        MaterialStyleListTile(
          leading: FaIcon(
            FontAwesomeIcons.circleInfo,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          title: LocaleKeys.about_title.tr(),
          onTap: () async {
            final applicationVersion =
                '${await di.sl<PackageInformation>().version} (${await di.sl<PackageInformation>().buildNumber})';
            if (!context.mounted) return;
            showAboutDialog(
              context: context,
              applicationIcon: SizedBox(
                height: 50,
                child: Image.asset('assets/logos/logo.png'),
              ),
              applicationName: 'Tautulli Remote',
              applicationVersion: applicationVersion,
              applicationLegalese: LocaleKeys.about_legalese.tr(),
            );
          },
        ),
      ],
    );
  }
}
