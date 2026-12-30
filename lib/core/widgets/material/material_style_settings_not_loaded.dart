import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../features/logging/presentation/pages/material/material_style_logs_page.dart';
import '../../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../../features/settings/presentation/pages/material/material_style_data_dump_page.dart';
import '../../../translations/locale_keys.g.dart';
import '../../helpers/docs_links_helper.dart';
import '../../pages/material/material_style_status_page.dart';
import '../base/settings_error_navigator.dart';

class MaterialStyleSettingsNotLoaded extends StatelessWidget {
  const MaterialStyleSettingsNotLoaded({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        if (state is SettingsInProgress) {
          return Scaffold(
            body: MaterialStyleStatusPage(
              message: LocaleKeys.settings_loading_message.tr(),
              action: CircularProgressIndicator(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          );
        }

        return SettingsErrorNavigator(
          onGenerateRoute: (_) => MaterialPageRoute(
            builder: (_) => const _SettingsErrorPage(),
          ),
        );
      },
    );
  }
}

class _SettingsErrorPage extends StatelessWidget {
  const _SettingsErrorPage();

  @override
  Widget build(BuildContext context) {
    final messageKey = context.watch<SettingsBloc>().state is SettingsFailure
        ? LocaleKeys.settings_load_failed_message
        : LocaleKeys.settings_load_error_message;

    return Scaffold(
      body: SafeArea(
        child: MaterialStyleStatusPage(
          scrollable: true,
          message: messageKey.tr(),
          action: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.onSurface),
                onPressed: () async {
                  await launchUrlString(mode: LaunchMode.externalApplication, docsSupportUrl);
                },
                child: const Text(LocaleKeys.contact_support_title).tr(),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const MaterialStyleLogsPage(),
                      ),
                    ),
                    child: const Text(LocaleKeys.logs_title).tr(),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        fullscreenDialog: true,
                        builder: (context) => const MaterialStyleDataDumpPage(),
                      ),
                    ),
                    child: const Text(LocaleKeys.data_dump_title).tr(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
