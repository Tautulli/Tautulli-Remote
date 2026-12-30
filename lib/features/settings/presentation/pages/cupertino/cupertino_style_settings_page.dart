import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/widgets/cupertino/cupertino_style_page_scaffold.dart';
import '../../../../push/presentation/bloc/push_health_bloc.dart';
import '../../../../push/presentation/bloc/push_sub_bloc.dart';
import '../../../../../translations/locale_keys.g.dart';
import '../../bloc/settings_bloc.dart';
import '../../widgets/cupertino/buttons/cupertino_style_register_server_button.dart';
import '../../widgets/cupertino/cupertino_style_app_update_alert_card.dart';
import '../../widgets/cupertino/cupertino_style_notifications_alert_card.dart';
import '../../widgets/cupertino/groups/cupertino_style_about_group.dart';
import '../../widgets/cupertino/groups/cupertino_style_app_settings_group.dart';
import '../../widgets/cupertino/groups/cupertino_style_help_and_support_group.dart';
import '../../widgets/cupertino/groups/cupertino_style_more_group.dart';
import '../../widgets/cupertino/groups/cupertino_style_servers_group.dart';

class CupertinoStyleSettingsPage extends StatelessWidget {
  final bool showBackButton;
  final String? previousPageTitle;

  const CupertinoStyleSettingsPage({
    super.key,
    this.showBackButton = false,
    this.previousPageTitle,
  });

  static const routeName = '/settings';

  @override
  Widget build(BuildContext context) {
    return CupertinoStyleSettingsView(
      showBackButton: showBackButton,
      previousPageTitle: previousPageTitle,
    );
  }
}

class CupertinoStyleSettingsView extends StatefulWidget {
  final bool showBackButton;
  final String? previousPageTitle;

  const CupertinoStyleSettingsView({
    super.key,
    required this.showBackButton,
    this.previousPageTitle,
  });

  @override
  State<CupertinoStyleSettingsView> createState() => _CupertinoStyleSettingsViewState();
}

class _CupertinoStyleSettingsViewState extends State<CupertinoStyleSettingsView> {
  @override
  void initState() {
    super.initState();
    context.read<PushHealthBloc>().add(PushHealthCheck());
    context.read<PushSubBloc>().add(PushSubCheck());
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoStylePageScaffold(
      showBackButton: widget.showBackButton,
      previousPageTitle: widget.previousPageTitle,
      middle: const Text(LocaleKeys.settings_title).tr(),
      child: ListView(
        children: [
          BlocBuilder<SettingsBloc, SettingsState>(
            builder: (context, state) {
              state as SettingsSuccess;

              if (state.appSettings.appUpdateAvailable) {
                return const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: CupertinoStyleAppUpdateAlertCard(),
                );
              }

              return const SizedBox.shrink();
            },
          ),
          BlocBuilder<SettingsBloc, SettingsState>(
            builder: (context, state) {
              if (state is SettingsSuccess &&
                  (!state.appSettings.notificationsBannerDismissed || state.appSettings.notificationsConsented)) {
                return const CupertinoStyleNotificationsAlertCard();
              }

              return const SizedBox.shrink();
            },
          ),
          const CupertinoStyleServersGroup(),
          const CupertinoStyleRegisterServerButton(),
          const CupertinoStyleAppSettingsGroup(),
          const CupertinoStyleHelpAndSupportGroup(),
          const CupertinoStyleMoreGroup(),
          const CupertinoStyleAboutGroup(),
        ],
      ),
    );
  }
}
