import 'package:easy_localization/easy_localization.dart';
import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';
import 'package:system_theme/system_theme.dart';

import '../../../../../core/device_info/device_info.dart';
import '../../../../../core/helpers/demo_data_helper.dart';
import '../../../../../core/package_information/package_information.dart';
import '../../../../../core/widgets/base/sensitive_text.dart';
import '../../../../../core/widgets/material/material_style_card.dart';
import '../../../../../core/widgets/material/material_style_heading.dart';
import '../../../../../core/widgets/material/material_style_list_tile.dart';
import '../../../../../core/widgets/material/material_style_list_tile_chevron.dart';
import '../../../../../core/widgets/material/material_style_list_tile_group.dart';
import '../../../../../core/widgets/material/material_style_page_body.dart';
import '../../../../../dependency_injection.dart' as di;
import '../../../../../translations/locale_keys.g.dart';
import '../../../../announcements/presentation/bloc/announcements_bloc.dart';
import '../../../../push/presentation/bloc/push_health_bloc.dart';
import '../../../../push/presentation/bloc/push_status_bloc.dart';
import '../../bloc/settings_bloc.dart';
import 'material_style_demo_panel_page.dart';

class MaterialStyleDataDumpPage extends StatefulWidget {
  const MaterialStyleDataDumpPage({super.key});

  @override
  State<MaterialStyleDataDumpPage> createState() => _MaterialStyleDataDumpPageState();
}

class _MaterialStyleDataDumpPageState extends State<MaterialStyleDataDumpPage> {
  @override
  void initState() {
    super.initState();
    context.read<PushHealthBloc>().add(PushHealthCheck());
    // When opened from the settings error screen, a reload would close this page.
    final settingsBloc = context.read<SettingsBloc>();
    if (settingsBloc.state is SettingsSuccess) settingsBloc.add(const SettingsLoad(updateServerInfo: false));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di.sl<PushStatusBloc>()
        ..add(
          PushStatusLoad(),
        ),
      child: const MaterialStyleDataDumpView(),
    );
  }
}

class MaterialStyleDataDumpView extends StatelessWidget {
  const MaterialStyleDataDumpView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        forceMaterialTransparency: true,
        title: const Text(LocaleKeys.data_dump_title).tr(),
      ),
      body: MaterialStylePageBody(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(8, 8, 8, 8 + MediaQuery.paddingOf(context).bottom),
          child: Column(
            children: [
              if (demoDataEnabled) ...[
                MaterialStyleListTileGroup(
                  listTiles: [
                    MaterialStyleListTile(
                      leading: FaIcon(
                        FontAwesomeIcons.sliders,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      title: 'Demo Panel',
                      trailing: const MaterialStyleListTileChevron(),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => const MaterialStyleDemoPanelPage()),
                      ),
                    ),
                  ],
                ),
                const Gap(8),
              ],
              MaterialStyleCard(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      FaIcon(
                        FontAwesomeIcons.triangleExclamation,
                        color: Theme.of(context).colorScheme.onErrorContainer,
                      ),
                      const Gap(16),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              LocaleKeys.data_dump_warning_line_1,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onErrorContainer,
                              ),
                            ).tr(),
                            Text(
                              LocaleKeys.data_dump_warning_line_2,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onErrorContainer,
                              ),
                            ).tr(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Gap(8),
              const _DeviceDetails(),
              const Gap(8),
              const _AppDetails(),
              const Gap(8),
              BlocBuilder<SettingsBloc, SettingsState>(
                builder: (context, state) {
                  if (state is SettingsSuccess) return _AppSettings(settingsState: state);

                  return _SettingDumpGroup(
                    title: 'App Settings',
                    widgetList: [Center(child: const Text(LocaleKeys.settings_load_failed_message).tr())],
                  );
                },
              ),
              const Gap(8),
              const _PushStatus(),
              const Gap(8),
              const _AnnouncementsDumpGroup(),
              const Gap(8),
              BlocBuilder<SettingsBloc, SettingsState>(
                builder: (context, state) {
                  return state is SettingsSuccess ? _ServerDumpGroup(settingsState: state) : const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingDumpGroup extends StatelessWidget {
  final String title;
  final List<Widget> widgetList;

  const _SettingDumpGroup({
    required this.title,
    required this.widgetList,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: MaterialStyleHeading(text: title),
        ),
        const Gap(8),
        MaterialStyleCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: widgetList,
            ),
          ),
        ),
      ],
    );
  }
}

class _DataDumpRowHeading extends StatelessWidget {
  final String text;

  const _DataDumpRowHeading(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _DataDumpRow extends StatelessWidget {
  final List<Widget> children;

  const _DataDumpRow({
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: children,
        ),
        const Divider(),
      ],
    );
  }
}

class _DeviceDetails extends StatelessWidget {
  const _DeviceDetails();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final orientation = MediaQuery.orientationOf(context);
    final textScaler = MediaQuery.textScalerOf(context);
    return _SettingDumpGroup(
      title: 'Device Details',
      widgetList: [
        _DataDumpRow(
          children: [
            const _DataDumpRowHeading('Aspect Ratio'),
            const Gap(16),
            Text(size.aspectRatio.toString()),
          ],
        ),
        _DataDumpRow(
          children: [
            const _DataDumpRowHeading('Longest Side'),
            const Gap(16),
            Text(size.longestSide.toString()),
          ],
        ),
        _DataDumpRow(
          children: [
            const _DataDumpRowHeading('Name'),
            const Gap(16),
            FutureBuilder(
              future: di.sl<DeviceInfo>().model,
              builder: (context, snapshot) {
                return Text(snapshot.data.toString());
              },
            ),
          ],
        ),
        _DataDumpRow(
          children: [
            const _DataDumpRowHeading('Orientation'),
            const Gap(16),
            Text(orientation.toString()),
          ],
        ),
        _DataDumpRow(
          children: [
            const _DataDumpRowHeading('Platform'),
            const Gap(16),
            Text(di.sl<DeviceInfo>().platform),
          ],
        ),
        _DataDumpRow(
          children: [
            const _DataDumpRowHeading('Shortest Side'),
            const Gap(16),
            Text(size.shortestSide.toString()),
          ],
        ),
        _DataDumpRow(
          children: [
            const _DataDumpRowHeading('Text Scale Factor'),
            const Gap(16),
            Text(textScaler.scale(1).toString()),
          ],
        ),
        _DataDumpRow(
          children: [
            const _DataDumpRowHeading('Unique ID'),
            const Gap(16),
            Expanded(
              child: FutureBuilder(
                future: di.sl<DeviceInfo>().uniqueId,
                builder: (context, snapshot) {
                  return Text(
                    snapshot.data.toString(),
                    textAlign: TextAlign.end,
                  ).sensitive();
                },
              ),
            ),
          ],
        ),
        _DataDumpRow(
          children: [
            const _DataDumpRowHeading('Version'),
            const Gap(16),
            FutureBuilder(
              future: di.sl<DeviceInfo>().version,
              builder: (context, snapshot) {
                return Text(snapshot.data.toString());
              },
            ),
          ],
        ),
        _DataDumpRow(
          children: [
            const _DataDumpRowHeading('System Accent'),
            const Gap(16),
            Text(
              defaultTargetPlatform.supportsAccentColor ? SystemTheme.accentColor.accent.hex : 'Unsupported',
              // style: TextStyle(
              //   color: defaultTargetPlatform.supportsAccentColor ? SystemTheme.accentColor.accent : null,
              // ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AppDetails extends StatelessWidget {
  const _AppDetails();

  @override
  Widget build(BuildContext context) {
    return _SettingDumpGroup(
      title: 'App Details',
      widgetList: [
        _DataDumpRow(
          children: [
            const _DataDumpRowHeading('Version'),
            const Gap(16),
            FutureBuilder(
              future: di.sl<PackageInformation>().version,
              builder: (context, snapshot) {
                return Text(snapshot.data.toString());
              },
            ),
          ],
        ),
        _DataDumpRow(
          children: [
            const _DataDumpRowHeading('Build Number'),
            const Gap(16),
            FutureBuilder(
              future: di.sl<PackageInformation>().buildNumber,
              builder: (context, snapshot) {
                return Text(snapshot.data.toString());
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _AppSettings extends StatelessWidget {
  final SettingsSuccess settingsState;

  const _AppSettings({
    required this.settingsState,
  });

  @override
  Widget build(BuildContext context) {
    return _SettingDumpGroup(
      title: 'App Settings',
      widgetList: settingsState.appSettings
          .dump()
          .entries
          .map(
            (e) => _DataDumpRow(
              children: [
                GestureDetector(
                  onLongPress: e.key == 'Patch'
                      ? () async {
                          final shorebirdUpdater = ShorebirdUpdater();
                          final status = await shorebirdUpdater.checkForUpdate();

                          if (di.sl<DeviceInfo>().platform == 'ios' && await di.sl<DeviceInfo>().version < 10) {
                            HapticFeedback.vibrate();
                          } else {
                            HapticFeedback.heavyImpact();
                          }

                          if (status == UpdateStatus.outdated) {
                            Fluttertoast.showToast(
                              toastLength: Toast.LENGTH_LONG,
                              msg: 'Patch available, please wait...',
                            );

                            await shorebirdUpdater.update();

                            Fluttertoast.showToast(
                              toastLength: Toast.LENGTH_LONG,
                              msg: 'Patch downloaded, restart app to apply',
                            );
                          } else {
                            Fluttertoast.showToast(
                              toastLength: Toast.LENGTH_SHORT,
                              msg: 'No patch available',
                            );
                          }
                        }
                      : null,
                  child: _DataDumpRowHeading(e.key),
                ),
                const Gap(16),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Builder(
                      builder: (context) {
                        if (e.key == 'Theme Custom Color') {
                          return Text(
                            settingsState.appSettings.themeCustomColor.hex,
                            style: TextStyle(color: settingsState.appSettings.themeCustomColor),
                          );
                        }

                        return Text(e.value, textAlign: TextAlign.end);
                      },
                    ),
                  ),
                ),
              ],
            ),
          )
          .toList(),
    );
  }
}

/// Shows the relay device id, a digest prefix, rather than the push token it
/// derives from, which is a bearer credential and must not leave the device.

class _PushStatus extends StatelessWidget {
  const _PushStatus();

  @override
  Widget build(BuildContext context) {
    return _SettingDumpGroup(
      title: 'Push Status',
      widgetList: [
        BlocBuilder<PushHealthBloc, PushHealthState>(
          builder: (context, state) {
            return _DataDumpRow(
              children: [
                const _DataDumpRowHeading('Can Connect to Relay'),
                const Gap(16),
                if (state is PushHealthSuccess) const Text('true'),
                if (state is PushHealthFailure) const Text('false'),
                if (state is PushHealthInProgress) const Text('checking'),
              ],
            );
          },
        ),
        BlocBuilder<PushStatusBloc, PushStatusState>(
          builder: (context, state) {
            if (state is PushStatusFailure) {
              return const Center(
                child: Text('Error Loading Push Status'),
              );
            }
            if (state is PushStatusSuccess) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _DataDumpRow(
                    children: [
                      const _DataDumpRowHeading('Notification Permission'),
                      const Gap(16),
                      Expanded(
                        child: Text(
                          state.hasNotificationPermission.toString(),
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                  _DataDumpRow(
                    children: [
                      const _DataDumpRowHeading('Opted In'),
                      const Gap(16),
                      Text(
                        state.isOptedIn.toString(),
                      ),
                    ],
                  ),
                  _DataDumpRow(
                    children: [
                      const _DataDumpRowHeading('Subscribed'),
                      const Gap(16),
                      Text(
                        state.isSubscribed.toString(),
                      ),
                    ],
                  ),
                  _DataDumpRow(
                    children: [
                      const _DataDumpRowHeading('Relay Device ID'),
                      const Gap(16),
                      Expanded(
                        child: Text(
                          state.relayDeviceId,
                          textAlign: TextAlign.end,
                        ).sensitive(),
                      ),
                    ],
                  ),
                  _DataDumpRow(
                    children: [
                      const _DataDumpRowHeading('Notifications Sent Today'),
                      const Gap(16),
                      Expanded(
                        child: Text(
                          state.usage.used?.toString() ?? LocaleKeys.notifications_fair_use_limit_pending.tr(),
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                  _DataDumpRow(
                    children: [
                      const _DataDumpRowHeading('Fair Use Limit'),
                      const Gap(16),
                      Expanded(
                        child: Text(
                          state.limits.maximum != null
                              ? state.limits.maximum.toString()
                              : LocaleKeys.notifications_fair_use_limit_pending.tr(),
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                  _DataDumpRow(
                    children: [
                      const _DataDumpRowHeading('Fair Use Resets'),
                      const Gap(16),
                      Expanded(
                        child: Text(
                          // Always UTC midnight, so seconds and milliseconds carry nothing.
                          state.usage.resetsAt != null
                              ? DateFormat('y-MM-dd HH:mm').format(state.usage.resetsAt!.toLocal())
                              : LocaleKeys.notifications_fair_use_limit_pending.tr(),
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }

            return const Center(
              child: Text('Loading Push Status'),
            );
          },
        ),
      ],
    );
  }
}

class _AnnouncementsDumpGroup extends StatelessWidget {
  const _AnnouncementsDumpGroup();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AnnouncementsBloc, AnnouncementsState>(
      builder: (context, state) {
        if (state is AnnouncementsSuccess) {
          return _SettingDumpGroup(
            title: 'Announcements',
            widgetList: [
              _DataDumpRow(
                children: [
                  const _DataDumpRowHeading('Unread'),
                  const Gap(16),
                  Expanded(
                    child: Text(
                      state.unread.toString(),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
              _DataDumpRow(
                children: [
                  const _DataDumpRowHeading('Total'),
                  const Gap(16),
                  Expanded(
                    child: Text(
                      state.announcementList.length.toString(),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
              _DataDumpRow(
                children: [
                  const _DataDumpRowHeading('Filtered'),
                  const Gap(16),
                  Expanded(
                    child: Text(
                      (state.announcementList.length - state.filteredList.length).toString(),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
              _DataDumpRow(
                children: [
                  const _DataDumpRowHeading('Max ID'),
                  const Gap(16),
                  Expanded(
                    child: Text(
                      state.maxId.toString(),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
              _DataDumpRow(
                children: [
                  const _DataDumpRowHeading('Last Read ID'),
                  const Gap(16),
                  Expanded(
                    child: Text(
                      state.lastReadAnnouncementId.toString(),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ],
          );
        }
        if (state is AnnouncementsFailure) {}

        return Container();
      },
    );
  }
}

class _ServerDumpGroup extends StatelessWidget {
  final SettingsSuccess settingsState;

  const _ServerDumpGroup({
    required this.settingsState,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: settingsState.serverList
          .map(
            (server) => _SettingDumpGroup(
              title: server.plexName,
              widgetList: [
                _DataDumpRow(
                  children: [
                    const _DataDumpRowHeading('ID'),
                    const Gap(16),
                    Text(server.id.toString()),
                  ],
                ),
                _DataDumpRow(
                  children: [
                    const _DataDumpRowHeading('Sort Index'),
                    const Gap(16),
                    Text(server.sortIndex.toString()),
                  ],
                ),
                _DataDumpRow(
                  children: [
                    const _DataDumpRowHeading('Plex Identifier'),
                    const Gap(16),
                    Expanded(
                      child: Text(
                        server.plexIdentifier,
                        textAlign: TextAlign.end,
                      ).sensitive(),
                    ),
                  ],
                ),
                _DataDumpRow(
                  children: [
                    const _DataDumpRowHeading('Tautulli ID'),
                    const Gap(16),
                    Expanded(
                      child: Text(
                        server.tautulliId,
                        textAlign: TextAlign.end,
                      ).sensitive(),
                    ),
                  ],
                ),
                _DataDumpRow(
                  children: [
                    const _DataDumpRowHeading('Primary Address'),
                    const Gap(16),
                    Expanded(
                      child: Text(
                        server.primaryConnectionAddress,
                        textAlign: TextAlign.end,
                      ).sensitive(),
                    ),
                  ],
                ),
                _DataDumpRow(
                  children: [
                    const _DataDumpRowHeading('Primary Protocol'),
                    const Gap(16),
                    Expanded(
                      child: Text(
                        server.primaryConnectionProtocol,
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
                _DataDumpRow(
                  children: [
                    const _DataDumpRowHeading('Primary Domain'),
                    const Gap(16),
                    Expanded(
                      child: Text(
                        server.primaryConnectionDomain,
                        textAlign: TextAlign.end,
                      ).sensitive(),
                    ),
                  ],
                ),
                _DataDumpRow(
                  children: [
                    const _DataDumpRowHeading('Primary Path'),
                    const Gap(16),
                    Expanded(
                      child: Text(
                        server.primaryConnectionPath ?? '',
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
                _DataDumpRow(
                  children: [
                    const _DataDumpRowHeading('Secondary Address'),
                    const Gap(16),
                    Expanded(
                      child: Text(
                        server.secondaryConnectionAddress ?? '',
                        textAlign: TextAlign.end,
                      ).sensitive(enabled: server.secondaryConnectionAddress != null),
                    ),
                  ],
                ),
                _DataDumpRow(
                  children: [
                    const _DataDumpRowHeading('Secondary Protocol'),
                    const Gap(16),
                    Text(server.secondaryConnectionProtocol ?? ''),
                  ],
                ),
                _DataDumpRow(
                  children: [
                    const _DataDumpRowHeading('Secondary Domain'),
                    const Gap(16),
                    Expanded(
                      child: Text(
                        server.secondaryConnectionDomain ?? '',
                        textAlign: TextAlign.end,
                      ).sensitive(enabled: server.secondaryConnectionDomain != null),
                    ),
                  ],
                ),
                _DataDumpRow(
                  children: [
                    const _DataDumpRowHeading('Secondary Path'),
                    const Gap(16),
                    Expanded(
                      child: Text(
                        server.secondaryConnectionPath ?? '',
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
                _DataDumpRow(
                  children: [
                    const _DataDumpRowHeading('Device Token'),
                    const Gap(16),
                    Expanded(
                      child: Text(
                        server.deviceToken,
                        textAlign: TextAlign.end,
                      ).sensitive(),
                    ),
                  ],
                ),
                _DataDumpRow(
                  children: [
                    const _DataDumpRowHeading('Primary Active'),
                    const Gap(16),
                    Text(server.primaryActive.toString()),
                  ],
                ),
                _DataDumpRow(
                  children: [
                    const _DataDumpRowHeading('Push Registered'),
                    const Gap(16),
                    Text(server.pushRegistered.toString()),
                  ],
                ),
                _DataDumpRow(
                  children: [
                    const _DataDumpRowHeading('Plex Pass'),
                    const Gap(16),
                    Text(server.plexPass.toString()),
                  ],
                ),
                _DataDumpRow(
                  children: [
                    const _DataDumpRowHeading('Date Format'),
                    const Gap(16),
                    Text(server.dateFormat ?? ''),
                  ],
                ),
                _DataDumpRow(
                  children: [
                    const _DataDumpRowHeading('Time Format'),
                    const Gap(16),
                    Text(server.timeFormat ?? ''),
                  ],
                ),
                _DataDumpRow(
                  children: [
                    const _DataDumpRowHeading('Custom Headers'),
                    const Gap(16),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: server.customHeaders
                            .map(
                              (header) => Text(
                                '{${header.key} : ${header.value}}',
                                textAlign: TextAlign.end,
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )
          .toList(),
    );
  }
}
