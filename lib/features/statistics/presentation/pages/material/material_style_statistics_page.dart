import 'dart:math';

import 'package:badges/badges.dart' as badges;
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/helpers/asset_helper.dart';
import '../../../../../core/helpers/color_palette_helper.dart';
import '../../../../../core/pages/material/material_style_status_page.dart';
import '../../../../../core/types/bloc_status.dart';
import '../../../../../core/types/tautulli_types.dart';
import '../../../../../core/widgets/material/bottom_sheets/material_style_time_range_bottom_sheet.dart';
import '../../../../../core/widgets/material/material_style_icon_card.dart';
import '../../widgets/material/bottom_sheets/material_style_statistic_type_bottom_sheet.dart';
import '../../../../../core/widgets/material/material_style_page_body.dart';
import '../../../../../core/widgets/material/material_style_poster_card.dart';
import '../../../../../core/widgets/material/material_style_scaffold_with_inner_drawer.dart';
import '../../../../../core/widgets/material/material_style_refresh_indicator.dart';
import '../../../../../dependency_injection.dart' as di;
import '../../../../../translations/locale_keys.g.dart';
import '../../../../libraries/data/models/library_table_model.dart';
import '../../../../libraries/presentation/widgets/material/material_style_library_card.dart';
import '../../../../media/data/models/media_model.dart';
import '../../../../media/presentation/pages/material/material_style_media_page.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../../users/data/models/user_table_model.dart';
import '../../../../users/presentation/widgets/material/material_style_user_card.dart';
import '../../../data/models/statistic_data_model.dart';
import '../../../data/models/statistic_model.dart';
import '../../bloc/statistics_bloc.dart';
import '../../widgets/base/top_statistic_details.dart';
import '../../widgets/base/top_users_statistic_details.dart';
import '../../widgets/base/last_watched_statistic_details.dart';
import '../../widgets/base/most_concurrent_statistic_details.dart';
import '../../widgets/base/popular_statistic_details.dart';
import '../../widgets/material/material_style_statistics_heading.dart';
import '../../widgets/base/top_libraries_statistic_details.dart';
import '../../widgets/base/top_platforms_statistic_details.dart';
import 'material_style_individual_statistic_page.dart';
import '../../../../../core/widgets/material/material_style_fold_aware.dart';
import '../../../../../core/widgets/base/list_detail_layout.dart';
import '../../../../../core/widgets/material/material_style_detail_placeholder.dart';

class MaterialStyleStatisticsPage extends StatelessWidget {
  const MaterialStyleStatisticsPage({super.key});

  static const routeName = '/statistics';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di.sl<StatisticsBloc>(param1: context.read<SettingsBloc>()),
      child: const MaterialStyleStatisticsView(),
    );
  }
}

class MaterialStyleStatisticsView extends StatefulWidget {
  const MaterialStyleStatisticsView({super.key});

  @override
  State<MaterialStyleStatisticsView> createState() => _MaterialStyleStatisticsViewState();
}

class _MaterialStyleStatisticsViewState extends State<MaterialStyleStatisticsView> {
  late ServerModel _server;
  late PlayMetricType _statsType;
  int _timeRange = 30;
  late StatisticsBloc _statisticsBloc;
  late SettingsBloc _settingsBloc;

  @override
  void initState() {
    super.initState();

    _statisticsBloc = context.read<StatisticsBloc>();
    _settingsBloc = context.read<SettingsBloc>();
    final settingsState = _settingsBloc.state as SettingsSuccess;

    _server = settingsState.appSettings.activeServer;
    _statsType = settingsState.appSettings.statisticsStatType;
    _timeRange = settingsState.appSettings.statisticsTimeRange;

    _statisticsBloc.add(
      StatisticsFetched(
        server: _server,
        timeRange: _timeRange,
        statsType: _statsType,
      ),
    );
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
          _server = state.appSettings.activeServer;

          _statisticsBloc.add(
            StatisticsFetched(
              server: _server,
              timeRange: _timeRange,
              statsType: _statsType,
              freshFetch: true,
            ),
          );
        }
      },
      child: MaterialStyleScaffoldWithInnerDrawer(
        title: const Text(LocaleKeys.statistics_title).tr(),
        actions: _server.id != null ? _appBarActions() : [],
        body: ListDetailLayout(
          dividerColor: Theme.of(context).dividerColor,
          routeBuilder: (builder) => MaterialPageRoute(builder: builder),
          placeholderBuilder: (context) => const MaterialStyleDetailPlaceholder(icon: FontAwesomeIcons.listOl),
          list: BlocBuilder<StatisticsBloc, StatisticsState>(
            builder: (context, state) {
              List<Widget> statsListWidgets = _buildStatListWidgets(context, state.statList);

              return MaterialStylePageBody(
                child: MaterialStyleRefreshIndicator(
                  loading: state.status == BlocStatus.initial,
                  empty: statsListWidgets.isEmpty,
                  onRefresh: () {
                    _statisticsBloc.add(
                      StatisticsFetched(
                        server: _server,
                        timeRange: _timeRange,
                        statsType: _statsType,
                        freshFetch: true,
                      ),
                    );

                    return Future.value(null);
                  },
                  child: Builder(
                    builder: (context) {
                      if (statsListWidgets.isEmpty) {
                        if (state.status == BlocStatus.failure) {
                          return MaterialStyleStatusPage(
                            scrollable: true,
                            message: state.message ?? '',
                            suggestion: state.suggestion ?? '',
                          );
                        }
                        if (state.status == BlocStatus.success) {
                          return MaterialStyleStatusPage(
                            scrollable: true,
                            message: LocaleKeys.statistics_empty_message.tr(),
                          );
                        }
                      }

                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        // Customized padding due to stat list widgets
                        padding: EdgeInsets.only(
                          top: 4,
                          left: 8,
                          right: 8,
                          bottom: MediaQuery.paddingOf(context).bottom,
                        ),
                        children: statsListWidgets,
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _appBarActions() {
    return [
      IconButton(
        tooltip: LocaleKeys.statistic_type_title.tr(),
        icon: FaIcon(
          _statsType == PlayMetricType.plays ? FontAwesomeIcons.hashtag : FontAwesomeIcons.solidClock,
          color: Theme.of(context).colorScheme.onSurface,
          size: 20,
        ),
        onPressed: () async {
          final result = await showMaterialStyleBottomSheet<PlayMetricType>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            builder: (_) => MaterialStyleStatisticTypeBottomSheet(
              initialValue: _statsType,
            ),
          );

          if (!mounted) return;

          if (result != null && result != _statsType) {
            setState(() {
              _statsType = result;
            });

            _settingsBloc.add(SettingsUpdateStatisticsStatType(_statsType));

            _statisticsBloc.add(
              StatisticsFetched(
                server: _server,
                timeRange: _timeRange,
                statsType: _statsType,
                freshFetch: true,
              ),
            );
          }
        },
      ),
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
            color: Theme.of(context).colorScheme.onSurface,
            size: 20,
          ),
        ),
        onPressed: () async {
          final result = await showMaterialStyleBottomSheet<int>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            builder: (_) => MaterialStyleTimeRangeBottomSheet(
              initialValue: _timeRange,
            ),
          );

          if (!mounted) return;

          if (result != null && result != _timeRange) {
            setState(() {
              _timeRange = result;
            });

            _settingsBloc.add(SettingsUpdateStatisticsTimeRange(_timeRange));

            _statisticsBloc.add(
              StatisticsFetched(
                server: _server,
                timeRange: _timeRange,
                statsType: _statsType,
                freshFetch: true,
              ),
            );
          }
        },
      ),
    ];
  }

  List<Widget> _buildStatListWidgets(BuildContext context, List<StatisticModel> statList) {
    List<Widget> widgetList = [];

    for (var i = 0; i < statList.length; i++) {
      final StatisticModel stat = statList[i];
      final int displayCount = min(5, stat.stats.length);

      if (stat.stats.isNotEmpty) {
        widgetList.add(
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 12, bottom: 6),
            child: MaterialStyleStatisticsHeading(
              stat: stat,
              onTap: stat.stats.length > displayCount
                  ? () {
                      openDetail(
                        context,
                        builder: (context) => BlocProvider.value(
                          value: _statisticsBloc,
                          child: MaterialStyleIndividualStatisticPage(
                            server: _server,
                            statIdType: stat.statIdType,
                          ),
                        ),
                        selectionKey: ('stat', stat.statIdType),
                        fallbackRoute: (builder) => MaterialPageRoute(builder: builder),
                      );
                    }
                  : null,
            ),
          ),
        );

        // Limit displayed items to 5
        for (var j = 0; j < displayCount; j++) {
          final StatisticDataModel statData = stat.stats[j];

          late MediaType? mediaType;
          switch (statData.mediaType) {
            case MediaType.album:
              mediaType = MediaType.artist;
              break;
            case MediaType.episode:
              mediaType = MediaType.show;
              break;
            case MediaType.season:
              mediaType = MediaType.show;
              break;
            case MediaType.track:
              mediaType = MediaType.artist;
              break;
            default:
              mediaType = statData.mediaType;
              break;
          }

          final media = MediaModel(
            grandparentRatingKey: statData.grandparentRatingKey,
            grandparentTitle: statData.grandparentTitle,
            imageUri: statData.posterUri,
            // live: statData.live,
            mediaIndex: statData.mediaIndex,
            mediaType: mediaType,
            parentMediaIndex: statData.parentMediaIndex,
            // parentRatingKey: statData.parentRatingKey,
            // parentTitle: statData.parentTitle,
            ratingKey: statData.ratingKey,
            title: statData.title,
            year: statData.year,
          );

          if ([
            StatIdType.topTv,
            StatIdType.topMovies,
            StatIdType.topMusic,
          ].contains(stat.statIdType)) {
            widgetList.add(
              SelectedCardBorder(
                selected: ListDetailLayout.isSelected(context, ('stat', stat.statIdType, statData.ratingKey)),
                color: Theme.of(context).colorScheme.primary,
                child: MaterialStylePosterCard(
                  mediaType: statData.mediaType,
                  uri: statData.posterUri,
                  details: TopStatisticDetails(
                    statData: statData,
                    textColor: Theme.of(context).colorScheme.onSurface,
                  ),
                  onTap: () => openDetail(
                    context,
                    builder: (context) => MaterialStyleMediaPage(
                      server: _server,
                      media: media,
                    ),
                    selectionKey: ('stat', stat.statIdType, statData.ratingKey),
                    fallbackRoute: (builder) => MaterialPageRoute(builder: builder),
                  ),
                ),
              ),
            );
          }

          if ([
            StatIdType.popularTv,
            StatIdType.popularMovies,
            StatIdType.popularMusic,
          ].contains(stat.statIdType)) {
            widgetList.add(
              SelectedCardBorder(
                selected: ListDetailLayout.isSelected(context, ('stat', stat.statIdType, statData.ratingKey)),
                color: Theme.of(context).colorScheme.primary,
                child: MaterialStylePosterCard(
                  mediaType: statData.mediaType,
                  uri: statData.posterUri,
                  details: PopularStatisticDetails(
                    statData: statData,
                    textColor: Theme.of(context).colorScheme.onSurface,
                  ),
                  onTap: () => openDetail(
                    context,
                    builder: (context) => MaterialStyleMediaPage(
                      server: _server,
                      media: media,
                    ),
                    selectionKey: ('stat', stat.statIdType, statData.ratingKey),
                    fallbackRoute: (builder) => MaterialPageRoute(builder: builder),
                  ),
                ),
              ),
            );
          }

          if (stat.statIdType == StatIdType.lastWatched) {
            widgetList.add(
              SelectedCardBorder(
                selected: ListDetailLayout.isSelected(context, ('stat', stat.statIdType, statData.ratingKey)),
                color: Theme.of(context).colorScheme.primary,
                child: MaterialStylePosterCard(
                  mediaType: statData.mediaType,
                  uri: statData.posterUri,
                  details: LastWatchedStatisticDetails(
                    statData: statData,
                    textColor: Theme.of(context).colorScheme.onSurface,
                  ),
                  onTap: () => openDetail(
                    context,
                    builder: (context) => MaterialStyleMediaPage(
                      server: _server,
                      media: media.copyWith(mediaType: statData.mediaType),
                    ),
                    selectionKey: ('stat', stat.statIdType, statData.ratingKey),
                    fallbackRoute: (builder) => MaterialPageRoute(builder: builder),
                  ),
                ),
              ),
            );
          }

          if (stat.statIdType == StatIdType.topUsers) {
            widgetList.add(
              MaterialStyleUserCard(
                server: _server,
                user: UserTableModel(
                  userId: statData.userId,
                  lastSeen: statData.lastPlay,
                  friendlyName: statData.friendlyName,
                  userThumb: statData.userThumb,
                ),
                fetchUser: true,
                details: TopUsersStatisticDetails(
                  statData: statData,
                  textColor: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            );
          }

          if (stat.statIdType == StatIdType.topPlatforms) {
            widgetList.add(
              MaterialStyleIconCard(
                background: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: TautulliColorPalette.mapPlatformToColor(
                        statData.platformName,
                      ),
                    ),
                  ),
                ),
                icon: SvgPicture.asset(
                  AssetHelper.mapPlatformToPath(statData.platformName),
                  colorFilter: ColorFilter.mode(
                    Theme.of(context).colorScheme.onSurface,
                    BlendMode.srcIn,
                  ),
                ),
                details: TopPlatformsStatisticDetails(
                  statData: statData,
                  textColor: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            );
          }

          if (stat.statIdType == StatIdType.mostConcurrent) {
            widgetList.add(
              MaterialStyleIconCard(
                icon: SvgPicture.asset('assets/icons/concurrent.svg'),
                details: MostConcurrentStatisticDetails(
                  statData: statData,
                  textColor: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            );
          }

          if (stat.statIdType == StatIdType.topLibraries) {
            widgetList.add(
              MaterialStyleLibraryCard(
                library: LibraryTableModel(
                  iconUri: statData.iconUri,
                  sectionId: statData.sectionId,
                  sectionType: statData.sectionType,
                  sectionName: statData.sectionName,
                  thumb: statData.thumb,
                  backgroundUri: statData.posterUri,
                  lastAccessed: statData.lastPlay,
                  isActive: true,
                ),
                details: TopLibrariesStatisticDetails(
                  statData: statData,
                  textColor: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            );
          }

          widgetList.add(const Gap(8));
        }
      }
    }

    return widgetList;
  }
}
