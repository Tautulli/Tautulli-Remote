import 'package:badges/badges.dart' as badges;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/pages/material/material_style_status_page.dart';
import '../../../../../core/types/tautulli_types.dart';
import '../../../../../core/widgets/material/bottom_sheets/material_style_time_range_bottom_sheet.dart';
import '../../../../../core/widgets/material/material_style_page_body.dart';
import '../../../../../core/widgets/material/material_style_refresh_indicator.dart';
import '../../../../../core/widgets/material/material_style_scaffold_with_inner_drawer.dart';
import '../../../../../dependency_injection.dart' as di;
import '../../../../../translations/locale_keys.g.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../../users/presentation/bloc/users_bloc.dart';
import '../../bloc/graphs_bloc.dart';
import '../../widgets/material/bottom_sheets/material_style_graphs_options_bottom_sheet.dart';
import '../../widgets/material/material_style_graph_tips_dialog.dart';
import '../../widgets/material/material_style_media_type_graphs_tab.dart';
import '../../widgets/material/material_style_play_totals_graphs_tab.dart';
import '../../widgets/material/material_style_stream_type_graphs_tab.dart';
import '../../../../../core/widgets/material/material_style_fold_aware.dart';

class MaterialStyleGraphsPage extends StatelessWidget {
  const MaterialStyleGraphsPage({super.key});

  static const routeName = '/graphs';

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => di.sl<GraphsBloc>(param1: context.read<SettingsBloc>()),
        ),
        BlocProvider(
          create: (context) => di.sl<UsersBloc>(param1: context.read<SettingsBloc>()),
        ),
      ],
      child: const MaterialStyleGraphsView(),
    );
  }
}

class MaterialStyleGraphsView extends StatefulWidget {
  const MaterialStyleGraphsView({super.key});

  @override
  State<MaterialStyleGraphsView> createState() => _MaterialStyleGraphsViewState();
}

class _MaterialStyleGraphsViewState extends State<MaterialStyleGraphsView> {
  late ServerModel _server;
  late int? _userId;
  late PlayMetricType _yAxis;
  int _timeRange = 30;
  late GraphsBloc _graphsBloc;
  late UsersBloc _usersBloc;
  late SettingsBloc _settingsBloc;

  @override
  void initState() {
    super.initState();

    _graphsBloc = context.read<GraphsBloc>();
    _settingsBloc = context.read<SettingsBloc>();
    _usersBloc = context.read<UsersBloc>();
    final settingsState = _settingsBloc.state as SettingsSuccess;

    _server = settingsState.appSettings.activeServer;
    _userId = _graphsBloc.state.userId ?? -1;
    _yAxis = settingsState.appSettings.graphYAxis;
    _timeRange = settingsState.appSettings.graphTimeRange;

    _graphsBloc.add(
      GraphsFetched(
        server: _server,
        yAxis: _yAxis,
        timeRange: _timeRange,
        userId: _userId,
      ),
    );

    _usersBloc.add(
      UsersFetched(
        server: _server,
      ),
    );

    if (!settingsState.appSettings.graphTipsShown) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        return showMaterialStyleDialog(
          context: context,
          builder: (context) => const MaterialStyleGraphTipsDialog(),
        );
      });
      _settingsBloc.add(const SettingsUpdateGraphTipsShown(true));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsBloc, SettingsState>(
      listenWhen: (previous, current) {
        if (previous is SettingsSuccess && current is SettingsSuccess) {
          if (previous.appSettings.activeServer != current.appSettings.activeServer) {
            return true;
          }
        }
        return false;
      },
      listener: (ctx, state) {
        if (state is SettingsSuccess) {
          setState(() {
            _server = state.appSettings.activeServer;
            _userId = -1;
          });

          _graphsBloc.add(
            GraphsFetched(
              server: _server,
              userId: _userId,
              yAxis: _yAxis,
              timeRange: _timeRange,
            ),
          );
          _usersBloc.add(
            UsersFetched(
              server: _server,
            ),
          );
        }
      },
      child: MaterialStyleScaffoldWithInnerDrawer(
        title: const Text(LocaleKeys.graphs_title).tr(),
        actions: _server.id != null ? _appBarActions() : [],
        body: MaterialStylePageBody(
          child: BlocBuilder<SettingsBloc, SettingsState>(
            builder: (context, state) {
              state as SettingsSuccess;
              if (state.serverList.isEmpty) {
                return MaterialStyleStatusPage(
                  message: LocaleKeys.error_message_no_servers.tr(),
                  suggestion: LocaleKeys.error_suggestion_register_server.tr(),
                );
              }

              return DefaultTabController(
                length: 3,
                child: Column(
                  children: [
                    TabBar(
                      labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                      tabs: [
                        Tab(text: LocaleKeys.media_type_title.tr()),
                        Tab(text: LocaleKeys.stream_type_title.tr()),
                        Tab(text: LocaleKeys.play_totals_title.tr()),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          MaterialStyleRefreshIndicator(
                            onRefresh: _refreshGraphs,
                            child: const MaterialStyleMediaTypeGraphsTab(),
                          ),
                          MaterialStyleRefreshIndicator(
                            onRefresh: _refreshGraphs,
                            child: const MaterialStyleStreamTypeGraphsTab(),
                          ),
                          MaterialStyleRefreshIndicator(
                            onRefresh: _refreshGraphs,
                            child: const MaterialStylePlayTotalsGraphsTab(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _refreshGraphs() async {
    _graphsBloc.add(
      GraphsFetched(
        server: _server,
        userId: _userId,
        yAxis: _yAxis,
        timeRange: _timeRange,
        freshFetch: true,
      ),
    );

    await _graphsBloc.stream.firstWhere((state) => !state.loading, orElse: () => _graphsBloc.state);
  }

  List<Widget> _appBarActions() {
    return [
      IconButton(
        tooltip: LocaleKeys.time_range_title.tr(),
        icon: badges.Badge(
          badgeAnimation: const badges.BadgeAnimation.fade(toAnimate: false),
          position: badges.BadgePosition.bottomEnd(bottom: -8, end: -8),
          badgeStyle: badges.BadgeStyle(
            badgeColor: Theme.of(context).colorScheme.primary,
            borderSide: BorderSide(
              width: 2,
              color: Theme.of(context).scaffoldBackgroundColor,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          ),
          badgeContent: Text(
            _timeRange < 100 ? _timeRange.toString() : '99+',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 8,
              color: Colors.black,
            ),
          ),
          child: FaIcon(
            FontAwesomeIcons.solidCalendarDays,
            size: 20,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        onPressed: () async {
          final result = await showMaterialStyleBottomSheet<int>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            builder: (_) => MaterialStyleTimeRangeBottomSheet(
              initialValue: _timeRange,
              hint: LocaleKeys.custom_time_range_dialog_content.tr(),
            ),
          );

          if (!mounted) return;

          if (result != null && result != _timeRange) {
            setState(() {
              _timeRange = result;
            });

            _settingsBloc.add(SettingsUpdateGraphTimeRange(_timeRange));

            _graphsBloc.add(
              GraphsFetched(
                server: _server,
                userId: _userId,
                yAxis: _yAxis,
                timeRange: _timeRange,
                freshFetch: true,
              ),
            );
          }
        },
      ),
      IconButton(
        tooltip: LocaleKeys.graphs_options_title.tr(),
        icon: badges.Badge(
          showBadge: _userId != -1,
          badgeAnimation: const badges.BadgeAnimation.fade(toAnimate: false),
          position: badges.BadgePosition.bottomEnd(bottom: -5, end: -5),
          badgeStyle: badges.BadgeStyle(
            badgeColor: Theme.of(context).colorScheme.primary,
            borderSide: BorderSide(
              width: 2,
              color: Theme.of(context).scaffoldBackgroundColor,
            ),
          ),
          child: FaIcon(
            FontAwesomeIcons.sliders,
            color: Theme.of(context).colorScheme.onSurface,
            size: 20,
          ),
        ),
        onPressed: _openOptionsSheet,
      ),
    ];
  }

  Future<void> _openOptionsSheet() async {
    final result = await showMaterialStyleBottomSheet<({int userId, PlayMetricType yAxis})>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider.value(
        value: _usersBloc,
        child: MaterialStyleGraphsOptionsBottomSheet(
          userId: _userId ?? -1,
          yAxis: _yAxis,
        ),
      ),
    );

    if (!mounted || result == null) return;
    if (result.userId == _userId && result.yAxis == _yAxis) return;

    if (result.yAxis != _yAxis) _settingsBloc.add(SettingsUpdateGraphYAxis(result.yAxis));

    setState(() {
      _userId = result.userId;
      _yAxis = result.yAxis;
    });

    _graphsBloc.add(
      GraphsFetched(
        server: _server,
        yAxis: _yAxis,
        timeRange: _timeRange,
        userId: _userId,
        freshFetch: true,
      ),
    );
  }
}
