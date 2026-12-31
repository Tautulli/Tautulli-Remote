import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../../core/helpers/custom_header_helper.dart';
import '../../../../../core/helpers/demo_data_helper.dart';
import '../../../../../core/helpers/theme_helper.dart';
import '../../../../../core/types/bloc_status.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_list_section.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_notched_cupertino_list_tile.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_page_scaffold.dart';
import '../../../../../dependency_injection.dart' as di;
import '../../../../../translations/locale_keys.g.dart';
import '../../bloc/clear_tautulli_image_cache_bloc.dart';
import '../../bloc/settings_bloc.dart';
import '../../widgets/cupertino/bottom_sheets/cupertino_style_custom_http_header_bottom_sheet.dart';
import '../../widgets/cupertino/buttons/cupertino_style_delete_server_button.dart';
import '../../widgets/cupertino/dialogs/cupertino_style_clear_tautulli_image_cache_dialog.dart';
import '../../widgets/cupertino/list_tiles/cupertino_style_custom_header_list_tile.dart';
import '../../widgets/cupertino/list_tiles/cupertino_style_server_device_token_list_tile.dart';
import '../../widgets/cupertino/list_tiles/cupertino_style_server_open_in_browser_list_tile.dart';
import '../../widgets/cupertino/list_tiles/cupertino_style_server_primary_connection_list_tile.dart';
import '../../widgets/cupertino/list_tiles/cupertino_style_server_secondary_connection_list_tile.dart';

class CupertinoStyleServerSettingsPage extends StatelessWidget {
  final bool showBackButton;
  final String? previousPageTitle;
  final int serverId;

  const CupertinoStyleServerSettingsPage({
    super.key,
    this.showBackButton = true,
    this.previousPageTitle,
    required this.serverId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di.sl<ClearTautulliImageCacheBloc>(param1: context.read<SettingsBloc>()),
      child: ServerSettingsIosView(
        showBackButton: showBackButton,
        serverId: serverId,
        previousPageTitle: previousPageTitle,
      ),
    );
  }
}

class ServerSettingsIosView extends StatelessWidget {
  final bool showBackButton;
  final String? previousPageTitle;
  final int serverId;

  const ServerSettingsIosView({
    super.key,
    required this.showBackButton,
    this.previousPageTitle,
    required this.serverId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SettingsBloc, SettingsState>(
      listener: (context, state) {
        if (state is SettingsSuccess) {
          final serverExists = state.serverList.any((s) => s.id == serverId);

          if (!serverExists && Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        }
      },
      builder: (context, state) {
        state as SettingsSuccess;

        // Display something after the state updates while we wait for the listener
        final serverExists = state.serverList.any((s) => s.id == serverId);
        if (!serverExists) return const SizedBox();

        final server = state.serverList.firstWhere(
          (server) => server.id == serverId,
        );

        final sortedHeaders = sortCustomHeaders(server.customHeaders);

        return CupertinoStylePageScaffold(
          showBackButton: showBackButton,
          previousPageTitle: previousPageTitle,
          middle: Text(serverDisplayName(server)),
          trailing: CupertinoStyleDeleteServerButton(
            serverId: serverId,
            server: server,
          ),
          child: BlocListener<ClearTautulliImageCacheBloc, ClearTautulliImageCacheState>(
            listener: (context, state) {
              if (state.server != null) {
                if (state.status == BlocStatus.success) {
                  Fluttertoast.showToast(
                    toastLength: Toast.LENGTH_LONG,
                    msg: LocaleKeys.clear_tautulli_image_cache_success_snackbar_message.tr(
                      args: [serverDisplayName(state.server!)],
                    ),
                  );

                  context.read<SettingsBloc>().add(SettingsClearCache());
                }

                if (state.status == BlocStatus.failure) {
                  Fluttertoast.showToast(
                    backgroundColor: CupertinoColors.destructiveRed,
                    textColor: CupertinoColors.black,
                    toastLength: Toast.LENGTH_LONG,
                    msg: LocaleKeys.clear_tautulli_image_cache_failure_snackbar_message.tr(
                      args: [serverDisplayName(state.server!)],
                    ),
                  );
                }
              }
            },
            child: ListView(
              children: [
                CupertinoStyleListSection(
                  headerText: LocaleKeys.connection_details_title.tr(),
                  children: [
                    CupertinoStyleServerPrimaryConnectionListTile(server: server),
                    CupertinoStyleServerSecondaryConnectionListTile(server: server),
                    CupertinoStyleServerDeviceTokenListTile(deviceToken: server.deviceToken),
                  ],
                ),
                CupertinoStyleListSection(
                  headerText: LocaleKeys.custom_http_headers_title.tr(),
                  children: sortedHeaders
                      .map(
                        (header) => CupertinoStyleCustomHeaderListTile(
                          forRegistration: false,
                          title: header.key,
                          subtitle: header.value,
                          tautulliId: server.tautulliId,
                        ),
                      )
                      .toList(),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: CupertinoButton.filled(
                    child: const Text(LocaleKeys.add_custom_http_header_title).tr(),
                    onPressed: () => showCupertinoModalPopup(
                      context: context,
                      builder: (context) => CupertinoStyleCustomHttpHeaderBottomSheet(
                        forRegistration: false,
                        tautulliId: server.tautulliId,
                        currentHeaders: server.customHeaders,
                      ),
                    ),
                  ),
                ),
                CupertinoStyleListSection(
                  headerText: LocaleKeys.other_title.tr(),
                  children: [
                    CupertinoStyleServerOpenInBrowserListTile(server: server),
                    CupertinoStyleNotchedCupertinoListTile(
                      titleText: LocaleKeys.clear_tautulli_image_cache_title.tr(args: [serverDisplayName(server)]),
                      subtitleText: LocaleKeys.clear_tautulli_image_cache_subtitle.tr(
                        args: [serverDisplayName(server)],
                      ),
                      leading: const FaIcon(
                        FontAwesomeIcons.eraser,
                        color: ThemeHelper.cupertinoListTileIconColor,
                        size: 21.3,
                      ),
                      onTap: () async => showCupertinoDialog(
                        context: context,
                        builder: (_) {
                          return BlocProvider.value(
                            value: context.read<ClearTautulliImageCacheBloc>(),
                            child: CupertinoStyleClearTautulliImageCacheDialog(
                              server: server,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
