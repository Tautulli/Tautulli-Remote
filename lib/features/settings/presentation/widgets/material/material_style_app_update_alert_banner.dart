import 'package:easy_localization/easy_localization.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../../../core/device_info/device_info.dart';
import '../../../../../core/helpers/color_palette_helper.dart';
import '../../../../../dependency_injection.dart' as di;
import '../../../../../translations/locale_keys.g.dart';

class MaterialStyleAppUpdateAlertBanner extends StatelessWidget {
  const MaterialStyleAppUpdateAlertBanner({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: MaterialBanner(
          margin: EdgeInsets.zero,
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          leading: const FaIcon(
            FontAwesomeIcons.download,
            size: 30,
            color: TautulliColorPalette.notWhite,
          ),
          content: const Text(
            LocaleKeys.app_update_available_message,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: TautulliColorPalette.notWhite,
            ),
          ).tr(),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: TautulliColorPalette.notWhite,
              ),
              onPressed: () async {
                String platform = di.sl<DeviceInfo>().platform;

                if (platform == 'ios') {
                  await launchUrlString(
                    'https://apps.apple.com/us/app/tautulli-remote/id1570909086',
                    mode: LaunchMode.externalApplication,
                  );
                } else if (platform == 'android') {
                  await launchUrlString(
                    'https://play.google.com/store/apps/details?id=com.tautulli.tautulli_remote',
                    mode: LaunchMode.externalApplication,
                  );
                }
              },
              child: const Text(LocaleKeys.update_title).tr(),
            ),
          ],
        ),
      ),
    );
  }
}
