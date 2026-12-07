import 'dart:ui';

import 'package:equatable/equatable.dart';

import '../../../../core/database/data/models/server_model.dart';
import '../../../../core/types/app_style.dart';
import '../../../../core/types/play_metric_type.dart';
import '../../../../core/types/theme_enhancement_type.dart';
import '../../../../core/types/theme_type.dart';

class AppSettingsModel extends Equatable {
  final ServerModel activeServer;
  final AppStyle appStyle;
  final bool appUpdateAvailable;
  final bool crashReporting;
  final bool disableImageBackgrounds;
  final bool doubleBackToExit;
  final int graphTimeRange;
  final bool graphTipsShown;
  final PlayMetricType graphYAxis;
  final Map<String, bool> historyFilter;
  final String homePage;
  final String librariesSort;
  final bool libraryMediaFullRefresh;
  final bool maskSensitiveInfo;
  final bool multiserverActivity;
  final bool notificationsBannerDismissed;
  final bool notificationsConsented;
  final String recentlyAddedFilter;
  final int? patch;
  final int refreshRate;
  final bool secret;
  final int serverTimeout;
  final bool showArchivedData;
  final PlayMetricType statisticsStatType;
  final int statisticsTimeRange;
  final ThemeType theme;
  final Color themeCustomColor;
  final ThemeEnhancementType themeEnhancement;
  final bool themeUseSystemColor;
  final bool useAtkinsonHyperlegible;
  final String usersSort;
  final bool wizardComplete;

  const AppSettingsModel({
    required this.activeServer,
    required this.appStyle,
    required this.appUpdateAvailable,
    required this.crashReporting,
    required this.disableImageBackgrounds,
    required this.doubleBackToExit,
    required this.graphTimeRange,
    required this.graphTipsShown,
    required this.graphYAxis,
    required this.historyFilter,
    required this.homePage,
    required this.librariesSort,
    required this.libraryMediaFullRefresh,
    required this.maskSensitiveInfo,
    required this.multiserverActivity,
    required this.notificationsBannerDismissed,
    required this.notificationsConsented,
    required this.patch,
    required this.recentlyAddedFilter,
    required this.refreshRate,
    required this.secret,
    required this.serverTimeout,
    required this.showArchivedData,
    required this.statisticsStatType,
    required this.statisticsTimeRange,
    required this.theme,
    required this.themeCustomColor,
    required this.themeEnhancement,
    required this.themeUseSystemColor,
    required this.useAtkinsonHyperlegible,
    required this.usersSort,
    required this.wizardComplete,
  });

  AppSettingsModel copyWith({
    ServerModel? activeServer,
    AppStyle? appStyle,
    bool? appUpdateAvailable,
    bool? crashReporting,
    bool? disableImageBackgrounds,
    bool? doubleBackToExit,
    int? graphTimeRange,
    bool? graphTipsShown,
    PlayMetricType? graphYAxis,
    Map<String, bool>? historyFilter,
    String? homePage,
    String? librariesSort,
    bool? libraryMediaFullRefresh,
    bool? maskSensitiveInfo,
    bool? multiserverActivity,
    bool? notificationsBannerDismissed,
    bool? notificationsConsented,
    int? patch,
    String? recentlyAddedFilter,
    int? refreshRate,
    bool? secret,
    int? serverTimeout,
    bool? showArchivedData,
    PlayMetricType? statisticsStatType,
    int? statisticsTimeRange,
    ThemeType? theme,
    Color? themeCustomColor,
    ThemeEnhancementType? themeEnhancement,
    bool? themeUseSystemColor,
    bool? useAtkinsonHyperlegible,
    String? usersSort,
    bool? wizardComplete,
  }) {
    return AppSettingsModel(
      activeServer: activeServer ?? this.activeServer,
      appStyle: appStyle ?? this.appStyle,
      appUpdateAvailable: appUpdateAvailable ?? this.appUpdateAvailable,
      crashReporting: crashReporting ?? this.crashReporting,
      disableImageBackgrounds: disableImageBackgrounds ?? this.disableImageBackgrounds,
      doubleBackToExit: doubleBackToExit ?? this.doubleBackToExit,
      graphTimeRange: graphTimeRange ?? this.graphTimeRange,
      graphTipsShown: graphTipsShown ?? this.graphTipsShown,
      graphYAxis: graphYAxis ?? this.graphYAxis,
      historyFilter: historyFilter ?? this.historyFilter,
      homePage: homePage ?? this.homePage,
      librariesSort: librariesSort ?? this.librariesSort,
      libraryMediaFullRefresh: libraryMediaFullRefresh ?? this.libraryMediaFullRefresh,
      maskSensitiveInfo: maskSensitiveInfo ?? this.maskSensitiveInfo,
      multiserverActivity: multiserverActivity ?? this.multiserverActivity,
      notificationsBannerDismissed: notificationsBannerDismissed ?? this.notificationsBannerDismissed,
      notificationsConsented: notificationsConsented ?? this.notificationsConsented,
      patch: patch ?? this.patch,
      recentlyAddedFilter: recentlyAddedFilter ?? this.recentlyAddedFilter,
      refreshRate: refreshRate ?? this.refreshRate,
      secret: secret ?? this.secret,
      serverTimeout: serverTimeout ?? this.serverTimeout,
      showArchivedData: showArchivedData ?? this.showArchivedData,
      statisticsStatType: statisticsStatType ?? this.statisticsStatType,
      statisticsTimeRange: statisticsTimeRange ?? this.statisticsTimeRange,
      theme: theme ?? this.theme,
      themeCustomColor: themeCustomColor ?? this.themeCustomColor,
      themeEnhancement: themeEnhancement ?? this.themeEnhancement,
      themeUseSystemColor: themeUseSystemColor ?? this.themeUseSystemColor,
      useAtkinsonHyperlegible: useAtkinsonHyperlegible ?? this.useAtkinsonHyperlegible,
      usersSort: usersSort ?? this.usersSort,
      wizardComplete: wizardComplete ?? this.wizardComplete,
    );
  }

  Map<String, String> dump() {
    return {
      'Active Server': '${activeServer.plexName} (${activeServer.id})',
      'App Style': appStyle.toString(),
      'App Update Available': appUpdateAvailable.toString(),
      'Crash Reporting': crashReporting.toString(),
      'Disable Image Backgrounds': disableImageBackgrounds.toString(),
      'Double Back To Exit': doubleBackToExit.toString(),
      'Graph Time Range': graphTimeRange.toString(),
      'Graph Tips Shown': graphTipsShown.toString(),
      'Graph Y Axis': graphYAxis.toString(),
      'History Filter': historyFilter.toString(),
      'Home Page': homePage,
      'Libraries Sort': librariesSort.toString(),
      'Library Media Full Refresh': libraryMediaFullRefresh.toString(),
      'Mask Sensitive Info': maskSensitiveInfo.toString(),
      'Multiserver Activity': multiserverActivity.toString(),
      'Notifications Banner Dismissed': notificationsBannerDismissed.toString(),
      'Notifications Privacy Accepted': notificationsConsented.toString(),
      'Patch': patch.toString(),
      'Recently Added Filter': recentlyAddedFilter,
      'Refresh Rate': refreshRate.toString(),
      'Server Timeout': serverTimeout.toString(),
      'Show Archived Data': showArchivedData.toString(),
      'Statistics Stat Type': statisticsStatType.toString(),
      'Statistics Time Range': statisticsTimeRange.toString(),
      'Theme': theme.themeName(),
      'Theme Custom Color': themeCustomColor.toString(),
      'Theme Enhancement': themeEnhancement.name(),
      'Theme Use System Color': themeUseSystemColor.toString(),
      'Use Atkinson Hyperlegible Font': useAtkinsonHyperlegible.toString(),
      'Users Sort': usersSort,
      'Wizard Complete': wizardComplete.toString(),
    };
  }

  @override
  List<Object?> get props => [
    activeServer,
    appStyle,
    appUpdateAvailable,
    crashReporting,
    disableImageBackgrounds,
    doubleBackToExit,
    graphTimeRange,
    graphTipsShown,
    graphYAxis,
    historyFilter,
    homePage,
    librariesSort,
    libraryMediaFullRefresh,
    maskSensitiveInfo,
    multiserverActivity,
    notificationsBannerDismissed,
    notificationsConsented,
    recentlyAddedFilter,
    patch,
    refreshRate,
    secret,
    serverTimeout,
    showArchivedData,
    statisticsStatType,
    statisticsTimeRange,
    theme,
    themeCustomColor,
    themeEnhancement,
    themeUseSystemColor,
    useAtkinsonHyperlegible,
    usersSort,
    wizardComplete,
  ];
}
