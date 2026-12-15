import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rate_my_app/rate_my_app.dart';

import '../../../../../core/widgets/material/material_style_detail_placeholder.dart';
import '../../../../../core/widgets/base/list_detail_layout.dart';
import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/pages/material/material_style_status_page.dart';
import '../../../../../core/rate_app/rate_app.dart';
import '../../../../../core/types/bloc_status.dart';
import '../../../../../core/widgets/base/freeze_when_hidden.dart';
import '../../../../../core/widgets/material/material_style_page_body.dart';
import '../../../../../core/widgets/material/material_style_scaffold_with_inner_drawer.dart';
import '../../../../../core/widgets/material/material_style_status_card.dart';
import '../../../../../core/widgets/material/material_style_refresh_indicator.dart';
import '../../../../../dependency_injection.dart' as di;
import '../../../../../translations/locale_keys.g.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../data/models/activity_model.dart';
import '../../../data/models/server_activity_model.dart';
import '../../bloc/activity_bloc.dart';
import '../../widgets/material/material_style_activity_card.dart';
import '../../widgets/material/material_style_activity_server_heading.dart';
import '../../widgets/material/material_style_server_activity_info_card.dart';

class MaterialStyleActivityPage extends StatelessWidget {
  const MaterialStyleActivityPage({super.key});

  static const routeName = '/activity';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di.sl<ActivityBloc>(param1: context.read<SettingsBloc>()),
      child: const MaterialStyleActivityView(),
    );
  }
}

class MaterialStyleActivityView extends StatefulWidget {
  const MaterialStyleActivityView({super.key});

  @override
  State<MaterialStyleActivityView> createState() => _MaterialStyleActivityViewState();
}

class _MaterialStyleActivityViewState extends State<MaterialStyleActivityView> with WidgetsBindingObserver {
  late ActivityBloc _activityBloc;
  late List<ServerModel> _serverList;
  late bool _multiserver;
  late String _activeServerId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!await initRateApp()) return;
      if (!mounted) return;
      if (rateApp.shouldOpenDialog) {
        rateApp.showRateDialog(
          context,
          ignoreNativeDialog: true,
          title: LocaleKeys.rate_app_title.tr(),
          message: LocaleKeys.rate_app_message.tr(),
          actionsBuilder: (context) => [
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.onSurface,
              ),
              onPressed: () async {
                await rateApp.callEvent(RateMyAppEventType.noButtonPressed);
                if (!context.mounted) return;
                Navigator.of(context).pop<RateMyAppDialogButton>(
                  RateMyAppDialogButton.no,
                );
              },
              child: const Text(LocaleKeys.dont_ask_again_message).tr(),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.onSurface,
              ),
              onPressed: () async {
                await rateApp.callEvent(RateMyAppEventType.laterButtonPressed);
                if (!context.mounted) return;
                Navigator.of(context).pop<RateMyAppDialogButton>(
                  RateMyAppDialogButton.later,
                );
              },
              child: const Text(LocaleKeys.later_title).tr(),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.onSurface,
              ),
              onPressed: () async {
                await rateApp.launchStore();
                await rateApp.callEvent(RateMyAppEventType.rateButtonPressed);
                if (!context.mounted) return;
                Navigator.of(context).pop<RateMyAppDialogButton>(
                  RateMyAppDialogButton.rate,
                );
              },
              child: const Text(LocaleKeys.review_title).tr(),
            ),
          ],
        );
      }
    });

    _activityBloc = context.read<ActivityBloc>();
    final settingsBloc = context.read<SettingsBloc>();
    final settingsState = settingsBloc.state as SettingsSuccess;

    _serverList = settingsState.serverList;
    _multiserver = settingsState.appSettings.multiserverActivity;
    _activeServerId = settingsState.appSettings.activeServer.tautulliId;

    _activityBloc.add(
      ActivityFetched(
        serverList: _serverList,
        multiserver: _multiserver,
        activeServerId: _activeServerId,
      ),
    );

    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _activityBloc.add(ActivityAutoRefreshStop());
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Take action if the app is paused or resumed
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.paused) {
      context.read<ActivityBloc>().add(ActivityAutoRefreshStop());
    }
    if (state == AppLifecycleState.resumed) {
      _activityBloc.add(
        ActivityFetched(
          serverList: _serverList,
          multiserver: _multiserver,
          activeServerId: _activeServerId,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsBloc, SettingsState>(
      listenWhen: (previous, current) {
        // If active server is changed and multiserver is not set then trigger an ActivityFetched
        if (previous is SettingsSuccess && current is SettingsSuccess) {
          if (previous.appSettings.activeServer != current.appSettings.activeServer &&
              !current.appSettings.multiserverActivity) {
            return true;
          }
        }
        return false;
      },
      listener: (context, state) {
        state as SettingsSuccess;

        _activeServerId = state.appSettings.activeServer.tautulliId;

        _activityBloc.add(
          ActivityFetched(
            serverList: _serverList,
            multiserver: _multiserver,
            activeServerId: _activeServerId,
            freshFetch: true,
          ),
        );
      },
      child: MaterialStyleScaffoldWithInnerDrawer(
        title: const Text(LocaleKeys.activity_title).tr(),
        body: ListDetailLayout(
          dividerColor: Theme.of(context).dividerColor,
          routeBuilder: (builder) => MaterialPageRoute(builder: builder),
          placeholderBuilder: (context) => const MaterialStyleDetailPlaceholder(icon: FontAwesomeIcons.tv),
          list: BlocBuilder<ActivityBloc, ActivityState>(
            builder: (context, state) {
              final content = LayoutBuilder(
                builder: (context, constraints) {
                  if (_multiserver && _serverList.length > 1) {
                    return _buildMultiserverActivity(
                      serverActivityModelList: state.serverActivityList,
                      screenWidth: constraints.maxWidth,
                    );
                  } else {
                    return _buildSingleServerActivity(
                      serverActivityModelList: state.serverActivityList,
                      freshFetch: state.freshFetch,
                      screenWidth: constraints.maxWidth,
                    );
                  }
                },
              );

              return FreezeWhenHidden(
                child: MaterialStyleRefreshIndicator(
                  loading: _isLoading(state),
                  loadingChild: MaterialStylePageBody(
                    loading: !_multiserver && !state.freshFetch,
                    child: content,
                  ),
                  onRefresh: () {
                    _activityBloc.add(
                      ActivityFetched(
                        serverList: _serverList,
                        multiserver: _multiserver,
                        activeServerId: _activeServerId,
                      ),
                    );

                    return Future.value();
                  },
                  child: MaterialStylePageBody(child: content),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  bool _isLoading(ActivityState state) {
    return state.serverActivityList.any(
      (server) => (_multiserver || server.tautulliId == _activeServerId) && server.status == BlocStatus.inProgress,
    );
  }

  Widget _buildSingleServerActivity({
    required List<ServerActivityModel> serverActivityModelList,
    required bool freshFetch,
    required double screenWidth,
  }) {
    List<Widget> serverActivityWidgets = [];

    final serverActivityMatch = serverActivityModelList.where((server) => server.tautulliId == _activeServerId);
    if (serverActivityMatch.isEmpty) {
      return MaterialStyleStatusPage(
        scrollable: true,
        message: LocaleKeys.error_message_no_servers.tr(),
        suggestion: LocaleKeys.error_suggestion_register_server.tr(),
      );
    }

    final ServerActivityModel firstServer = serverActivityMatch.first;

    if (firstServer.status == BlocStatus.failure) {
      return MaterialStyleStatusPage(
        scrollable: true,
        message: firstServer.failureMessage ?? '',
        suggestion: firstServer.failureSuggestion ?? '',
      );
    } else if (freshFetch) {
      return Center(
        child: CircularProgressIndicator(
          color: Theme.of(context).colorScheme.onSurface,
        ),
      );
    } else if (firstServer.activityList.isEmpty) {
      return MaterialStyleStatusPage(
        scrollable: true,
        message: LocaleKeys.activity_empty_message.tr(),
      );
    } else {
      // _serverList is cleared by the SettingsBloc listener before ActivityBloc processes the
      // deletion, so the active server may momentarily be absent from _serverList while still
      // present in the stale activity list. Also avoids redundant lookups inside the for loop.
      final serverMatch = _serverList.where((server) => server.tautulliId == firstServer.tautulliId);
      if (serverMatch.isEmpty) {
        return MaterialStyleStatusPage(
          scrollable: true,
          message: LocaleKeys.error_message_no_servers.tr(),
          suggestion: LocaleKeys.error_suggestion_register_server.tr(),
        );
      }
      final server = serverMatch.first;

      for (ActivityModel activityModel in firstServer.activityList) {
        serverActivityWidgets.add(
          MaterialStyleActivityCard(
            activity: activityModel,
            server: server,
          ),
        );
      }

      final int streamCount = firstServer.copyCount + firstServer.directPlayCount + firstServer.transcodeCount;
      late int crossAxisCount;

      if (screenWidth > 1000) {
        crossAxisCount = 3;
      } else if (screenWidth > 580) {
        crossAxisCount = 2;
      } else {
        crossAxisCount = 1;
      }

      return CustomScrollView(
        slivers: [
          if (streamCount > 0)
            SliverPadding(
              padding: const EdgeInsets.all(8),
              sliver: SliverToBoxAdapter(
                child: MaterialStyleServerActivityInfoCard(serverActivity: firstServer),
              ),
            ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(8, 0, 8, 8 + MediaQuery.paddingOf(context).bottom),
            sliver: SliverGrid.count(
              crossAxisCount: crossAxisCount,
              childAspectRatio:
                  (2 * screenWidth / (360 * 0.85 * MediaQuery.of(context).textScaler.scale(1))) / crossAxisCount,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              children: serverActivityWidgets,
            ),
          ),
        ],
      );
    }
  }

  Widget _buildMultiserverActivity({
    required List<ServerActivityModel> serverActivityModelList,
    required double screenWidth,
  }) {
    List<Widget> activityServerList = [];

    if (serverActivityModelList.isNotEmpty) {
      for (ServerActivityModel serverActivityModel in serverActivityModelList) {
        List<Widget> serverActivityList = [];
        if (serverActivityModel.status == BlocStatus.failure) {
          serverActivityList.add(
            MaterialStyleStatusCard(
              isFailure: true,
              message: serverActivityModel.failureMessage ?? '',
              suggestion: serverActivityModel.failureSuggestion,
            ),
          );
        } else if (serverActivityModel.activityList.isEmpty) {
          serverActivityList.add(
            MaterialStyleStatusCard(
              message: LocaleKeys.activity_empty_message.tr(),
            ),
          );
        } else {
          for (ActivityModel activityModel in serverActivityModel.activityList) {
            serverActivityList.add(
              MaterialStyleActivityCard(
                activity: activityModel,
                server: _serverList.firstWhere((server) => server.tautulliId == serverActivityModel.tautulliId),
              ),
            );
          }
        }

        final int streamCount =
            serverActivityModel.copyCount + serverActivityModel.directPlayCount + serverActivityModel.transcodeCount;
        late int crossAxisCount;

        if (screenWidth > 1000) {
          crossAxisCount = 3;
        } else if (screenWidth > 580) {
          crossAxisCount = 2;
        } else {
          crossAxisCount = 1;
        }

        activityServerList.add(
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            sliver: SliverStickyHeader(
              header: MaterialStyleActivityServerHeading(
                serverName: serverActivityModel.serverName,
                loading: serverActivityModel.status == BlocStatus.inProgress,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate(
                  [
                    if (streamCount > 0)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: MaterialStyleServerActivityInfoCard(serverActivity: serverActivityModel),
                      ),
                    GridView.count(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      crossAxisCount: crossAxisCount,
                      childAspectRatio:
                          (2 * screenWidth / (360 * 0.85 * MediaQuery.of(context).textScaler.scale(1))) /
                          crossAxisCount,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                      children: serverActivityList,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }

      return CustomScrollView(
        slivers: [
          ...activityServerList,
          SliverPadding(padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom)),
        ],
      );
    }

    return const SizedBox();
  }
}
