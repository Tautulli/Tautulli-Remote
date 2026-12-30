import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/helpers/color_palette_helper.dart';
import '../../../../../core/helpers/demo_data_helper.dart';
import '../../../../../core/helpers/docs_links_helper.dart';
import '../../../../../core/requirements/tautulli_version.dart';
import '../../../../../dependency_injection.dart' as di;
import '../../../../../translations/locale_keys.g.dart';
import '../../../../push/presentation/bloc/push_health_bloc.dart';
import '../../../../push/presentation/bloc/push_privacy_bloc.dart';
import '../../../../push/presentation/bloc/push_sub_bloc.dart';
import '../../../domain/usecases/settings.dart';
import '../../bloc/settings_bloc.dart';

class MaterialStyleSettingsAlertBanner extends StatelessWidget {
  const MaterialStyleSettingsAlertBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsBloc = context.read<SettingsBloc>();

    return BlocBuilder<PushPrivacyBloc, PushPrivacyState>(
      builder: (context, privacyState) {
        // If notification consent is false
        if (privacyState is PushPrivacyFailure) {
          return _SettingsAlertBannerContent(
            backgroundColor: Colors.deepOrange[900],
            title: LocaleKeys.notifications_data_privacy_not_accepted_title.tr(),
            message: const Text(
              LocaleKeys.notifications_data_privacy_not_accepted_content,
              style: TextStyle(
                color: TautulliColorPalette.notWhite,
              ),
            ).tr(),
            buttonOne: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: TautulliColorPalette.notWhite,
              ),
              onPressed: () => settingsBloc.add(
                const SettingsUpdateNotificationsBannerDismiss(true),
              ),
              child: const Text(LocaleKeys.dismiss_button).tr(),
            ),
            buttonTwo: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: TautulliColorPalette.notWhite,
              ),
              onPressed: () => Navigator.of(context).pushNamed('/notifications_privacy'),
              child: const Text(LocaleKeys.view_privacy_page_title).tr(),
            ),
          );
        }

        // If notification consent is true
        return BlocBuilder<PushSubBloc, PushSubState>(
          builder: (context, subState) {
            // If the phone does not allow notifications for the app
            if (subState is PushSubPermissionFailure) {
              return _SettingsAlertBannerContent(
                backgroundColor: Colors.deepOrange[900],
                title: LocaleKeys.notification_permission_dialog_title.tr(),
                message: const Text(
                  LocaleKeys.notification_permission_dialog_content,
                  style: TextStyle(
                    color: TautulliColorPalette.notWhite,
                  ),
                ).tr(),
                buttonOne: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: TautulliColorPalette.notWhite,
                  ),
                  onPressed: openAppSettings,
                  child: const Text(LocaleKeys.go_to_settings_title).tr(),
                ),
              );
            }

            return BlocBuilder<PushHealthBloc, PushHealthState>(
              builder: (context, healthState) {
                // If the push relay is not reachable
                if (healthState is PushHealthFailure) {
                  final foregroundColor = Theme.of(context).colorScheme.onErrorContainer;

                  return _SettingsAlertBannerContent(
                    foregroundColor: foregroundColor,
                    title: LocaleKeys.notifications_unreachable_title.tr(),
                    message: Text(
                      LocaleKeys.notifications_unreachable_content,
                      style: TextStyle(
                        color: foregroundColor,
                      ),
                    ).tr(),
                    buttonOne: TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: foregroundColor,
                      ),
                      onPressed: () {
                        context.read<PushHealthBloc>().add(PushHealthCheck());
                        context.read<PushSubBloc>().add(PushSubCheck());
                      },
                      child: const Text(LocaleKeys.check_again_title).tr(),
                    ),
                  );
                }

                // If the push relay is reachable but no push token was issued
                if (subState is PushSubTokenFailure) {
                  return _SettingsAlertBannerContent(
                    backgroundColor: Colors.deepOrange[900],
                    title: LocaleKeys.notifications_error_registration_title.tr(),
                    message: const Text(
                      LocaleKeys.notifications_error_registration_content,
                      style: TextStyle(
                        color: TautulliColorPalette.notWhite,
                      ),
                    ).tr(),
                    buttonOne: TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: TautulliColorPalette.notWhite,
                      ),
                      onPressed: () async {
                        await launchUrlString(
                          mode: LaunchMode.externalApplication,
                          docsNotificationsUrl,
                        );
                      },
                      child: const Text(LocaleKeys.learn_more_title).tr(),
                    ),
                  );
                }

                // If this device is subscribed but a server is too old to
                // deliver through the relay
                return BlocBuilder<SettingsBloc, SettingsState>(
                  builder: (context, settingsState) {
                    final outdatedServers = _serversWithoutPush(settingsState);
                    if (outdatedServers.isEmpty) {
                      // All checks passed do not display banner
                      return const SizedBox(height: 0, width: 0);
                    }

                    return _SettingsAlertBannerContent(
                      // Orange, matching the Cupertino card and the sibling
                      // "not subscribed" banner: something needs attention, but
                      // notifications are not broken yet.
                      backgroundColor: Colors.deepOrange[900],
                      title: LocaleKeys.notifications_server_outdated_title.tr(),
                      message: Text(
                        LocaleKeys.notifications_server_outdated_content.tr(
                          args: [
                            outdatedServers.map(serverDisplayName).join(', '),
                            MinimumVersion.tautulliServerPush.toString(),
                          ],
                        ),
                        style: const TextStyle(
                          color: TautulliColorPalette.notWhite,
                        ),
                      ),
                      buttonOne: TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: TautulliColorPalette.notWhite,
                        ),
                        onPressed: () async {
                          await launchUrlString(
                            mode: LaunchMode.externalApplication,
                            docsServerVersionUrl,
                          );
                        },
                        child: const Text(LocaleKeys.learn_more_title).tr(),
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}

/// Servers whose Tautulli cannot deliver through the relay.
///
/// Takes the settings state rather than reading the bloc, so the caller has to
/// subscribe to it: both settings pages hand this widget over as a `const`
/// instance, and Flutter short-circuits an identical child, so a banner derived
/// from a non-subscribing read would freeze at whatever the first build computed
/// and keep naming a server the user had since deleted.
///
/// Recomputed from the version each server reported at its last registration
/// rather than read from the stored `pushRegistered` flag, so that raising
/// [MinimumVersion.tautulliServerPush] in an app update takes effect on the next
/// build instead of waiting for every server to re-register. A server with no
/// recorded version is left alone, matching [MinimumVersion.supportsPush]'s
/// decision to fail open rather than warn about something it cannot read.
List<ServerModel> _serversWithoutPush(SettingsState settingsState) {
  if (settingsState is! SettingsSuccess) return const [];

  return settingsState.serverList.where((server) {
    final version = di.sl<Settings>().getLastRegisteredServerVersion(server.tautulliId);
    return version != null && !MinimumVersion.supportsPush(version);
  }).toList();
}

class _SettingsAlertBannerContent extends StatelessWidget {
  final Color? backgroundColor;
  final Color foregroundColor;
  final String title;
  final Widget? message;
  final TextButton? buttonOne;
  final TextButton? buttonTwo;

  const _SettingsAlertBannerContent({
    this.backgroundColor,
    this.foregroundColor = TautulliColorPalette.notWhite,
    required this.title,
    this.message,
    this.buttonOne,
    this.buttonTwo,
  }) : assert(buttonOne != null || buttonTwo != null);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: MaterialBanner(
          margin: EdgeInsets.zero,
          forceActionsBelow: true,
          backgroundColor: backgroundColor ?? Theme.of(context).colorScheme.errorContainer,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          leading: FaIcon(
            FontAwesomeIcons.triangleExclamation,
            size: 30,
            color: foregroundColor,
          ),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: foregroundColor,
                ),
              ),
              ?message,
            ],
          ),
          actions: [
            ?buttonOne,
            ?buttonTwo,
          ],
        ),
      ),
    );
  }
}
