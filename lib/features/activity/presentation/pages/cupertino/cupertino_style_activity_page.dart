import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';

import '../../../../../core/widgets/cupertino/cupertino_style_detail_placeholder.dart';
import '../../../../../core/widgets/base/list_detail_layout.dart';
import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/global_keys/global_keys.dart';
import '../../../../../core/pages/cupertino/cupertino_style_status_page.dart';
import '../../../../../core/types/bloc_status.dart';
import '../../../../../core/widgets/base/freeze_when_hidden.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_refresh_page.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_sliver_fill_remaining.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_status_card.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_page_scaffold.dart';
import '../../../../../dependency_injection.dart' as di;
import '../../../../../translations/locale_keys.g.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../data/models/activity_model.dart';
import '../../../data/models/server_activity_model.dart';
import '../../bloc/activity_bloc.dart';
import '../../widgets/cupertino/cupertino_style_activity_card.dart';
import '../../widgets/cupertino/cupertino_style_activity_server_heading.dart';
import '../../widgets/cupertino/cupertino_style_server_activity_info_card.dart';

class CupertinoStyleActivityPage extends StatelessWidget {
  final bool showBackButton;
  final String? previousPageTitle;

  const CupertinoStyleActivityPage({
    super.key,
    this.showBackButton = true,
    this.previousPageTitle,
  });

  static const routeName = '/activity';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di.sl<ActivityBloc>(param1: context.read<SettingsBloc>()),
      child: CupertinoStyleActivityView(
        showBackButton: showBackButton,
        previousPageTitle: previousPageTitle,
      ),
    );
  }
}

class CupertinoStyleActivityView extends StatefulWidget {
  final bool showBackButton;
  final String? previousPageTitle;

  const CupertinoStyleActivityView({
    super.key,
    required this.showBackButton,
    this.previousPageTitle,
  });

  @override
  State<CupertinoStyleActivityView> createState() => _CupertinoStyleActivityViewState();
}

class _CupertinoStyleActivityViewState extends State<CupertinoStyleActivityView> with WidgetsBindingObserver {
  late ActivityBloc _activityBloc;
  late List<ServerModel> _serverList;
  late bool _multiserver;
  late String _activeServerId;
  late Completer<void> _refreshCompleter;
  late DateTime _lastAutoRefresh;

  @override
  void initState() {
    super.initState();
    cupertinoTabController.addListener(_onActivityOpened);

    _activityBloc = context.read<ActivityBloc>();
    final settingsBloc = context.read<SettingsBloc>();
    final settingsState = settingsBloc.state as SettingsSuccess;

    _serverList = settingsState.serverList;
    _multiserver = settingsState.appSettings.multiserverActivity;
    _activeServerId = settingsState.appSettings.activeServer.tautulliId;

    _refreshCompleter = Completer<void>();
    _lastAutoRefresh = _activityBloc.state.lastAutoRefresh;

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
    if (!_refreshCompleter.isCompleted) _refreshCompleter.complete();
    cupertinoTabController.removeListener(_onActivityOpened);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _onActivityOpened() {
    if (cupertinoTabController.index == 0) {
      _activityBloc.add(
        ActivityFetched(
          serverList: _serverList,
          multiserver: _multiserver,
          activeServerId: _activeServerId,
        ),
      );
    }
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
    return MultiBlocListener(
      listeners: [
        //* Update information set in tab initstate when changed
        BlocListener<SettingsBloc, SettingsState>(
          listenWhen: (previous, current) {
            if (previous is SettingsSuccess && current is SettingsSuccess) {
              if (previous.serverList != current.serverList) {
                return true;
              }
              if (previous.appSettings.multiserverActivity != current.appSettings.multiserverActivity) {
                return true;
              }
              if (previous.appSettings.activeServer != current.appSettings.activeServer) {
                return true;
              }
            }
            return false;
          },
          listener: (context, state) {
            if (state is SettingsSuccess) {
              _serverList = state.serverList;
              _multiserver = state.appSettings.multiserverActivity;
              _activeServerId = state.appSettings.activeServer.tautulliId;
            }
          },
        ),
        //* If active server is changed and multiserver is not set then trigger an ActivityFetched
        BlocListener<SettingsBloc, SettingsState>(
          listenWhen: (previous, current) {
            if (previous is SettingsSuccess && current is SettingsSuccess) {
              if (previous.appSettings.activeServer != current.appSettings.activeServer &&
                  !current.appSettings.multiserverActivity) {
                return true;
              }
            }
            return false;
          },
          listener: (context, state) {
            if (state is SettingsSuccess) {
              _activeServerId = state.appSettings.activeServer.tautulliId;

              _activityBloc.add(
                ActivityFetched(
                  serverList: _serverList,
                  multiserver: _multiserver,
                  activeServerId: _activeServerId,
                  freshFetch: true,
                ),
              );
            }
          },
        ),
        //* Fetch activity again after the wizard is completed
        BlocListener<SettingsBloc, SettingsState>(
          listenWhen: (previous, current) {
            if (previous is SettingsSuccess && current is SettingsSuccess) {
              if (previous.appSettings.wizardComplete != current.appSettings.wizardComplete &&
                  current.serverList.isNotEmpty) {
                return true;
              }
            }
            return false;
          },
          listener: (context, state) {
            if (state is SettingsSuccess) {
              _activityBloc.add(
                ActivityFetched(
                  serverList: _serverList,
                  multiserver: _multiserver,
                  activeServerId: _activeServerId,
                  freshFetch: true,
                ),
              );
            }
          },
        ),
      ],
      child: BlocSelector<SettingsBloc, SettingsState, bool?>(
        selector: (state) {
          if (state is SettingsSuccess) {
            return state.appSettings.multiserverActivity;
          }
          return null;
        },
        builder: (context, multiserverEnabled) {
          return ListDetailLayout(
            dividerColor: CupertinoColors.separator.resolveFrom(context),
            routeBuilder: (builder) => CupertinoPageRoute(builder: builder),
            placeholderBuilder: (context) => const CupertinoStyleDetailPlaceholder(icon: CupertinoIcons.tv),
            list: CupertinoStylePageScaffold(
              showBackButton: widget.showBackButton,
              previousPageTitle: widget.previousPageTitle,
              showServerSelect: multiserverEnabled == false,
              middle: const Text(LocaleKeys.activity_title).tr(),
              child: BlocConsumer<ActivityBloc, ActivityState>(
                listener: (context, state) {
                  if (!_isLoading(state)) {
                    _refreshCompleter.complete();
                    _refreshCompleter = Completer();
                  }

                  if (state.lastAutoRefresh != _lastAutoRefresh) {
                    _lastAutoRefresh = state.lastAutoRefresh;
                  }
                },
                builder: (context, state) {
                  return FreezeWhenHidden(
                    child: LayoutBuilder(
                      builder: (context, constraints) => BlocBuilder<SettingsBloc, SettingsState>(
                        builder: (context, settingsState) {
                          settingsState as SettingsSuccess;

                          if (_multiserver && _serverList.length > 1) {
                            return _buildMultiserverActivity(
                              serverActivityModelList: state.serverActivityList,
                              screenWidth: constraints.maxWidth,
                            );
                          } else {
                            return _buildSingleServerActivity(
                              serverActivityModelList: state.serverActivityList,
                              freshFetch: state.freshFetch,
                              wizardComplete: settingsState.appSettings.wizardComplete,
                              screenWidth: constraints.maxWidth,
                            );
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  bool _isLoading(ActivityState state) {
    return state.serverActivityList.any(
      (server) => (_multiserver || server.tautulliId == _activeServerId) && server.status == BlocStatus.inProgress,
    );
  }

  Widget _statusWidget({required Widget child}) {
    return CupertinoStyleRefreshPage(
      onRefresh: () {
        if (_serverList.isEmpty) return Future.value();

        _activityBloc.add(
          ActivityFetched(
            serverList: _serverList,
            multiserver: _multiserver,
            activeServerId: _activeServerId,
          ),
        );

        return _refreshCompleter.future;
      },
      sliver: CupertinoStyleSliverFillRemaining(child: child),
    );
  }

  Widget _buildSingleServerActivity({
    required List<ServerActivityModel> serverActivityModelList,
    required bool freshFetch,
    required bool wizardComplete,
    required double screenWidth,
  }) {
    List<Widget> serverActivityWidgets = [];

    final serverActivityMatch = serverActivityModelList.where((server) => server.tautulliId == _activeServerId);
    if (serverActivityMatch.isEmpty) {
      if (!wizardComplete) {
        return CupertinoStyleStatusPage(
          message: LocaleKeys.waiting_for_wizard_message.tr(),
          action: const CupertinoActivityIndicator(),
        );
      }

      return _statusWidget(
        child: CupertinoStyleStatusPage(
          message: LocaleKeys.error_message_no_servers.tr(),
          suggestion: LocaleKeys.error_suggestion_register_server.tr(),
        ),
      );
    }

    final ServerActivityModel firstServer = serverActivityMatch.first;

    if (firstServer.status == BlocStatus.failure) {
      return _statusWidget(
        child: CupertinoStyleStatusPage(
          message: firstServer.failureMessage ?? '',
          suggestion: firstServer.failureSuggestion ?? '',
        ),
      );
    } else if (freshFetch) {
      return const Center(
        child: CupertinoActivityIndicator(),
      );
    } else if (firstServer.activityList.isEmpty) {
      return _statusWidget(
        child: CupertinoStyleStatusPage(message: LocaleKeys.activity_empty_message.tr()),
      );
    } else {
      // _serverList is cleared by the SettingsBloc listener before ActivityBloc processes the
      // deletion, so the active server may momentarily be absent from _serverList while still
      // present in the stale activity list. Also avoids redundant lookups inside the for loop.
      final serverMatch = _serverList.where((server) => server.tautulliId == firstServer.tautulliId);
      if (serverMatch.isEmpty) {
        return _statusWidget(
          child: CupertinoStyleStatusPage(
            message: LocaleKeys.error_message_no_servers.tr(),
            suggestion: LocaleKeys.error_suggestion_register_server.tr(),
          ),
        );
      }
      final server = serverMatch.first;

      for (ActivityModel activityModel in firstServer.activityList) {
        serverActivityWidgets.add(
          CupertinoStyleActivityCard(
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

      return CupertinoStyleRefreshPage(
        onRefresh: () {
          _activityBloc.add(
            ActivityFetched(
              serverList: _serverList,
              multiserver: _multiserver,
              activeServerId: _activeServerId,
            ),
          );

          return _refreshCompleter.future;
        },
        slivers: [
          if (streamCount > 0)
            SliverPadding(
              padding: const EdgeInsets.all(8),
              sliver: SliverToBoxAdapter(
                child: CupertinoStyleServerActivityInfoCard(serverActivity: firstServer),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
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
            CupertinoStyleStatusCard(
              isFailure: true,
              message: serverActivityModel.failureMessage ?? '',
              suggestion: serverActivityModel.failureSuggestion,
            ),
          );
        } else if (serverActivityModel.activityList.isEmpty) {
          serverActivityList.add(
            CupertinoStyleStatusCard(
              message: LocaleKeys.activity_empty_message.tr(),
            ),
          );
        } else {
          for (ActivityModel activityModel in serverActivityModel.activityList) {
            serverActivityList.add(
              CupertinoStyleActivityCard(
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
              header: CupertinoStyleActivityServerHeading(
                serverName: serverActivityModel.serverName,
                loading: serverActivityModel.status == BlocStatus.inProgress,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate(
                  [
                    if (streamCount > 0)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: CupertinoStyleServerActivityInfoCard(serverActivity: serverActivityModel),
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

      return CupertinoStyleRefreshPage(
        onRefresh: () {
          _activityBloc.add(
            ActivityFetched(
              serverList: _serverList,
              multiserver: _multiserver,
              activeServerId: _activeServerId,
            ),
          );

          return _refreshCompleter.future;
        },
        slivers: activityServerList,
      );
    }

    return const SizedBox();
  }
}
