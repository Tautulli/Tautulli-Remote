import 'dart:convert';
import 'dart:ui';

import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:system_theme/system_theme.dart';
import 'package:version/version.dart';

import '../models/plex_info_model.dart';
import '../models/register_device_model.dart';
import '../models/tautulli_date_formats_model.dart';
import '../../../../core/api/tautulli_connection_adapter.dart';
import '../../../../core/database/data/datasources/database.dart';
import '../../../../core/database/data/models/server_model.dart';
import '../../../../core/requirements/tautulli_version.dart';
import '../../../../core/device_info/device_info.dart';
import '../../../../core/error/exception.dart';
import '../../../../core/helpers/history_filter_helper.dart';
import '../../../../core/local_storage/local_storage.dart';
import '../../../../core/package_information/package_information.dart';
import '../../../../core/types/app_style.dart';
import '../../../../core/types/play_metric_type.dart';
import '../../../../core/types/theme_enhancement_type.dart';
import '../../../../core/types/theme_type.dart';
import '../../../../core/utilities/cast.dart';
import '../../../../dependency_injection.dart' as di;
import '../../../push/data/datasources/push_data_source.dart';
import '../../../push/domain/entities/push_status.dart';
import '../models/connection_address_model.dart';
import '../models/custom_header_model.dart';

abstract class SettingsDataSource {
  //* API Calls
  Future<Tuple2<bool, bool>> deleteImageCache(String tautulliId);

  Future<Tuple2<PlexInfoModel, bool>> getPlexInfo(String tautulliId);

  /// Returns the Tautulli version reported by the server, without registering.
  Future<Tuple2<String?, bool>> getTautulliVersion(String tautulliId);

  Future<Tuple2<TautulliDateFormatsModel, bool>> getDateFormats(
    String tautulliId,
  );

  Future<Tuple2<RegisterDeviceModel, bool>> registerDevice({
    required String connectionProtocol,
    required String connectionDomain,
    required String connectionPath,
    required String deviceToken,
    List<CustomHeaderModel>? customHeaders,
    bool trustCert,
    String? tautulliId,
  });

  //* Database Interactions
  Future<int> addServer(ServerModel server);

  Future<void> deleteServer(int id);

  Future<List<ServerModel>> getAllServers();

  Future<ServerModel?> getServerByTautulliId(String tautulliId);

  Future<int> updateConnectionInfo({
    required int id,
    required ConnectionAddressModel connectionAddress,
  });

  Future<int> updateCustomHeaders({
    required String tautulliId,
    required List<CustomHeaderModel> headers,
  });

  Future<int> updatePlexAndTautulliInfo(ServerModel server);

  Future<int> updatePrimaryActive({
    required String tautulliId,
    required bool primaryActive,
  });

  Future<int> updatePushRegistered({
    required String tautulliId,
    required bool pushRegistered,
  });

  Future<int> updateServer(ServerModel server);

  Future<void> updateServerSort({
    required int serverId,
    required int newIndex,
  });

  //* Store & Retrive Values
  // Active Server ID
  String getActiveServerId();
  Future<bool> setActiveServerId(String value);

  // AppStyle
  AppStyle getAppStyle();
  Future<bool> setAppStyle(AppStyle value);

  // App Update Available
  Future<bool> getAppUpdateAvailable();
  Future<bool> setStoreVersion(String value);

  // Crash Reporting
  bool getCrashReporting();
  Future<bool> setCrashReporting(bool value);

  // Custom Cert Hash List
  List<int> getCustomCertHashList();
  Future<bool> setCustomCertHashList(List<int> certHashList);

  // Disable Image Backgrounds
  bool getDisableImageBackgrounds();
  Future<bool> setDisableImageBackgrounds(bool value);

  // Double Back To Exit
  bool getDoubleBackToExit();
  Future<bool> setDoubleBackToExit(bool value);

  // Graph Time Range
  int getGraphTimeRange();
  Future<bool> setGraphTimeRange(int value);

  // Graph Tips Shown
  bool getGraphTipsShown();
  Future<bool> setGraphTipsShown(bool value);

  // Graph Y Axis
  PlayMetricType getGraphYAxis();
  Future<bool> setGraphYAxis(PlayMetricType value);

  // History Filter
  Map<String, bool> getHistoryFilter();
  Future<bool> setHistoryFilter(Map<String, bool> map);

  // Home Page
  String getHomePage();
  Future<bool> setHomePage(String value);

  // Last App Version
  String getLastAppVersion();
  Future<bool> setLastAppVersion(String value);

  // Last Read Announcement ID
  int getLastReadAnnouncementId();
  Future<bool> setLastReadAnnouncementId(int value);

  // Libraries Sort
  String getLibrariesSort();
  Future<bool> setLibrariesSort(String value);

  // Library Media Full Refresh
  bool getLibraryMediaFullRefresh();
  Future<bool> setLibraryMediaFullRefresh(bool value);

  // Mask Sensitive Info
  bool getMaskSensitiveInfo();
  Future<bool> setMaskSensitiveInfo(bool value);

  // Multiserver Activity
  bool getMultiserverActivity();
  Future<bool> setMultiserverActivity(bool value);

  // Notifications Banner Dismissed
  bool getNotificationsBannerDismissed();
  Future<bool> setNotificationsBannerDismissed(bool value);

  // Notifications Consented
  bool getNotificationsConsented();
  Future<bool> setNotificationsConsented(bool value);

  // Last Registered Push Token
  String? getLastRegisteredPushToken(String tautulliId);
  String? getLastRegisteredServerVersion(String tautulliId);
  Future<bool> setLastRegisteredServerVersion(String tautulliId, String value);

  // Recently Added Filter
  String getRecentlyAddedFilter();
  Future<bool> setRecentlyAddedFilter(String value);

  // Refresh Rate
  int getRefreshRate();
  Future<bool> setRefreshRate(int value);

  // Registration Update Needed
  bool getRegistrationUpdateNeeded();
  Future<bool> setRegistrationUpdateNeeded(bool value);

  // Secret
  bool getSecret();
  Future<bool> setSecret(bool value);

  // Server Timeout
  int getServerTimeout();
  Future<bool> setServerTimeout(int value);

  // Show Archived Data
  bool getShowArchivedData();
  Future<bool> setShowArchivedData(bool value);

  // Statistics Stats Type
  String getStatisticsStatType();
  Future<bool> setStatisticsStatType(PlayMetricType value);

  // Statistics Time Range
  int getStatisticsTimeRange();
  Future<bool> setStatisticsTimeRange(int value);

  // Use Atkinson Hyperlegible Font
  bool getUseAtkinsonHyperlegible();
  Future<bool> setUseAtkinsonHyperlegible(bool value);

  // Theme
  ThemeType getTheme();
  Future<bool> setTheme(ThemeType themeType);

  // Theme Custom Color
  Color getThemeCustomColor();
  Future<bool> setThemeCustomColor(Color color);

  // Theme Enhancement
  ThemeEnhancementType getThemeEnhancement();
  Future<bool> setThemeEnhancement(ThemeEnhancementType themeEnhancementType);

  // Theme Use System Color
  bool getThemeUseSystemColor();
  Future<bool> setThemeUseSystemColor(bool value);

  // Users Sort
  String getUsersSort();
  Future<bool> setUsersSort(String value);

  // Wizard Complete
  bool getWizardComplete();
  Future<bool> setWizardComplete(bool value);
}

const activeServerId = 'activeServerId';
const appStyle = 'appStyle';
const crashReporting = 'crashReporting';
const customCertHashList = 'customCertHashList';
const disableImageBackgrounds = 'disableImageBackgrounds';
const doubleBackToExit = 'doubleTapToExit';
const graphTimeRange = 'graphTimeRange';
const graphTipsShown = 'graphTipsShown';
const graphYAxis = 'graphYAxis';
const historyFilter = 'historyFilter';
const homePage = 'homePage';
const lastAppVersion = 'lastAppVersion';
const lastReadAnnouncementId = 'lastReadAnnouncementId';
const libraryMediaFullRefresh = 'libraryMediaFullRefresh';
const librariesSort = 'librariesSort';
const maskSensitiveInfo = 'maskSensitiveInfo';
const multiserverActivity = 'multiserverActivity';
// The stored keys keep their original names so consent already given carries
// over from the OneSignal era without prompting the user again.
const notificationsBannerDismissed = 'oneSignalBannerDismissed';
const notificationsConsented = 'oneSignalConsented';
// Per-server, so the keys carry the Tautulli id. A server that is removed
// leaves its keys behind; they are inert, and re-adding it registers anyway.
// Earlier builds kept one 'lastRegisteredPushToken' for every server; it is
// left behind, unread.
const lastRegisteredPushTokenPrefix = 'lastRegisteredPushToken_';
const lastRegisteredServerVersionPrefix = 'lastRegisteredServerVersion_';
const recentlyAddedFilter = 'recentlyAddedFilter';
const refreshRate = 'refreshRate';
const registrationUpdateNeeded = 'registrationUpdateNeeded';
const secret = 'secret';
const serverTimeout = 'serverTimeout';
const showArchivedData = 'showArchivedData';
const statisticsStatType = 'statisticsStatsType';
const statisticsTimeRange = 'statisticsTimeRange';
const storeVersion = 'storeVersion';
const theme = 'theme';
const themeCustomColor = 'themeCustomColor';
const themeEnhancement = 'themeEnhancement';
const themeUseSystemColor = 'themeUseSystemColor';
const useAtkinsonHyperlegible = 'userAtkinsonHyperlegible';
const usersSort = 'usersSort';
const wizardComplete = 'wizardComplete';

class SettingsDataSourceImpl implements SettingsDataSource {
  final DBProvider dbProvider;
  final DeviceInfo deviceInfo;
  final LocalStorage localStorage;
  final PackageInformation packageInfo;
  final TautulliConnectionAdapter Function() _adapterProvider;

  TautulliConnectionAdapter get _adapter => _adapterProvider();

  SettingsDataSourceImpl({
    required this.dbProvider,
    required this.deviceInfo,
    required this.localStorage,
    required this.packageInfo,
    required TautulliConnectionAdapter Function() adapterProvider,
  }) : _adapterProvider = adapterProvider;

  //* API Calls
  @override
  Future<Tuple2<bool, bool>> deleteImageCache(String tautulliId) async {
    final result = await _adapter.call(
      tautulliId: tautulliId,
      action: (client) => client.execute('delete_image_cache'),
    );

    return Tuple2(true, result.primaryActive);
  }

  @override
  Future<Tuple2<PlexInfoModel, bool>> getPlexInfo(String tautulliId) async {
    final result = await _adapter.call(
      tautulliId: tautulliId,
      action: (client) => client.execute('get_server_info'),
    );

    return Tuple2(PlexInfoModel.fromJson(result.data['data']), result.primaryActive);
  }

  @override
  Future<Tuple2<String?, bool>> getTautulliVersion(
    String tautulliId,
  ) async {
    final result = await _adapter.call(
      tautulliId: tautulliId,
      action: (client) => client.execute('get_tautulli_info'),
    );

    return Tuple2(
      Cast.castToString(result.data['data']['tautulli_version']),
      result.primaryActive,
    );
  }

  @override
  Future<Tuple2<TautulliDateFormatsModel, bool>> getDateFormats(
    String tautulliId,
  ) async {
    final result = await _adapter.call(
      tautulliId: tautulliId,
      action: (client) => client.execute('get_date_formats'),
    );

    final dateFormats = TautulliDateFormatsModel.fromJson(
      result.data['data'],
    );

    return Tuple2(dateFormats, result.primaryActive);
  }

  @override
  Future<Tuple2<RegisterDeviceModel, bool>> registerDevice({
    required String connectionProtocol,
    required String connectionDomain,
    required String connectionPath,
    required String deviceToken,
    List<CustomHeaderModel>? customHeaders,
    bool trustCert = false,
    String? tautulliId,
  }) async {
    // Registering without an identifier is worse than not registering: Tautulli
    // treats device_id as unique, so a stand-in value claims the row of every
    // other device that sent the same one, and the device it displaced stops
    // being notified with nothing to show why.
    final String? uniqueId = await deviceInfo.uniqueId;
    if (uniqueId == null) throw DeviceIdUnavailableException();
    final String deviceId = uniqueId;
    final String deviceName = await deviceInfo.model ?? 'unknown';
    final String pushToken = await _pushTokenToSend(tautulliId);
    final String platform = deviceInfo.platform;
    final String version = await packageInfo.version;

    // A token the server does not hold yet clears its record before sending: a
    // server that applies it but whose answer is lost must be left due for
    // another registration, not recorded as still holding the old token.
    if (tautulliId != null && getLastRegisteredPushToken(tautulliId) != pushToken) {
      await localStorage.setString('$lastRegisteredPushTokenPrefix$tautulliId', '');
    }

    final result = await _adapter.callDirect(
      protocol: connectionProtocol,
      domain: connectionDomain,
      path: connectionPath,
      apiKey: deviceToken,
      customHeaders: customHeaders,
      trustCert: trustCert,
      action: (client) => client.execute(
        'register_device',
        params: {
          'device_name': deviceName,
          'device_id': deviceId,
          'push_token': pushToken,
          // Sent explicitly so a server predating the push token does not fall
          // back to treating the device id as a OneSignal id.
          'onesignal_id': 'onesignal-disabled',
          'min_version': 'v${MinimumVersion.tautulliServer}',
          'platform': platform,
          'version': version,
        },
      ),
    );

    final Map<String, dynamic> responseData = result.data['data'];

    // If response data is missing tautulli_version throw ServerVersionException.
    if (!responseData.containsKey('tautulli_version')) {
      throw ServerVersionException();
    }

    final model = RegisterDeviceModel.fromJson(responseData);

    // Every registration passes through here, so this is the one place that
    // knows what each server was actually sent. push-disabled is recorded like
    // any token: the token itself survives a permission change, so a server told
    // push-disabled is only found again by comparing against this. Keyed by the
    // stored server the comparison reads, falling back to the id the response
    // reports for a server not stored yet.
    final recordId = tautulliId ?? model.serverId;
    if (recordId != null) {
      await localStorage.setString('$lastRegisteredPushTokenPrefix$recordId', pushToken);
    }

    return Tuple2(model, result.primaryActive);
  }

  /// Returns the push token to send to a server when registering with it.
  ///
  /// When notifications are on but Google doesn't provide a token:
  ///
  /// - Automatic registrations, which pass a [tautulliId], fail and are tried
  ///   again later. The server keeps the token it has.
  /// - Registrations by the user, which don't, go ahead. They send the token
  ///   that one of the app's servers already has, since all servers are sent the
  ///   same one, or [pushDisabled] if none has one. The app sends the current
  ///   token when it is next opened and can get it.
  Future<String> _pushTokenToSend(String? tautulliId) async {
    try {
      return await di.sl<PushDataSource>().tokenForRegistration;
    } on PushTokenUnavailableException {
      if (tautulliId != null) rethrow;

      final servers = await getAllServers();
      return servers
          .map((server) => getLastRegisteredPushToken(server.tautulliId))
          .nonNulls
          .firstWhere((token) => token.isNotEmpty && token != pushDisabled, orElse: () => pushDisabled);
    }
  }

  //* Database Interactions
  @override
  Future<int> addServer(ServerModel server) async {
    return await dbProvider.addServer(server);
  }

  @override
  Future<void> deleteServer(int id) async {
    return await dbProvider.deleteServer(id);
  }

  @override
  Future<List<ServerModel>> getAllServers() async {
    return await dbProvider.getAllServers();
  }

  @override
  Future<ServerModel?> getServerByTautulliId(String tautulliId) async {
    return await dbProvider.getServerByTautulliId(tautulliId);
  }

  @override
  Future<int> updateConnectionInfo({
    required int id,
    required ConnectionAddressModel connectionAddress,
  }) async {
    return await dbProvider.updateConnectionInfo(
      id: id,
      connectionAddress: connectionAddress,
    );
  }

  @override
  Future<int> updateCustomHeaders({
    required String tautulliId,
    required List<CustomHeaderModel> headers,
  }) async {
    return await dbProvider.updateCustomHeaders(
      tautulliId: tautulliId,
      headers: headers,
    );
  }

  @override
  Future<int> updatePlexAndTautulliInfo(ServerModel server) async {
    return await dbProvider.updatePlexAndTautulliInfo(server);
  }

  @override
  Future<int> updatePrimaryActive({
    required String tautulliId,
    required bool primaryActive,
  }) async {
    return await dbProvider.updatePrimaryActive(
      tautulliId: tautulliId,
      primaryActive: primaryActive,
    );
  }

  @override
  Future<int> updatePushRegistered({
    required String tautulliId,
    required bool pushRegistered,
  }) async {
    return await dbProvider.updatePushRegistered(
      tautulliId: tautulliId,
      pushRegistered: pushRegistered,
    );
  }

  @override
  Future<int> updateServer(ServerModel server) async {
    return await dbProvider.updateServer(server);
  }

  @override
  Future<void> updateServerSort({
    required int serverId,
    required int newIndex,
  }) async {
    return dbProvider.updateServerSort(
      serverId: serverId,
      newIndex: newIndex,
    );
  }

  //* Store & Retrive Values
  // Active Server ID
  @override
  String getActiveServerId() {
    return localStorage.getString(activeServerId) ?? '';
  }

  @override
  Future<bool> setActiveServerId(String value) {
    return localStorage.setString(activeServerId, value);
  }

  // AppStyle
  @override
  AppStyle getAppStyle() {
    final String defaultAppStyle = deviceInfo.platform == 'ios' ? 'cupertino' : 'material';

    String? appStyleString = localStorage.getString(appStyle) ?? defaultAppStyle;

    return Cast.castToAppStyle(appStyleString);
  }

  @override
  Future<bool> setAppStyle(AppStyle value) {
    return localStorage.setString(appStyle, value.toShortString());
  }

  // App Update Available
  @override
  Future<bool> getAppUpdateAvailable() async {
    final available = localStorage.getString(storeVersion) ?? '';
    if (available.isEmpty) return false;

    try {
      final installed = deviceInfo.platform == 'ios' ? await packageInfo.version : await packageInfo.buildNumber;
      return Version.parse(available) > Version.parse(installed);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> setStoreVersion(String value) {
    return localStorage.setString(storeVersion, value);
  }

  // Crash Reporting
  @override
  bool getCrashReporting() {
    return localStorage.getBool(crashReporting) ?? true;
  }

  @override
  Future<bool> setCrashReporting(bool value) {
    return localStorage.setBool(crashReporting, value);
  }

  // Custom Cert Hash List
  @override
  List<int> getCustomCertHashList() {
    List<String> stringList;
    List<int> intList = [];

    stringList = localStorage.getStringList(customCertHashList) ?? [];
    intList = stringList.map((i) => int.parse(i)).toList();

    return intList;
  }

  @override
  Future<bool> setCustomCertHashList(List<int> certHashList) {
    final List<String> stringList = certHashList.map((i) => i.toString()).toList();

    return localStorage.setStringList(customCertHashList, stringList);
  }

  // Disable Image Backgrounds
  @override
  bool getDisableImageBackgrounds() {
    return localStorage.getBool(disableImageBackgrounds) ?? false;
  }

  @override
  Future<bool> setDisableImageBackgrounds(bool value) {
    return localStorage.setBool(disableImageBackgrounds, value);
  }

  // Double Back To Exit
  @override
  bool getDoubleBackToExit() {
    return localStorage.getBool(doubleBackToExit) ?? false;
  }

  @override
  Future<bool> setDoubleBackToExit(bool value) {
    return localStorage.setBool(doubleBackToExit, value);
  }

  // Graphs Time Range
  @override
  int getGraphTimeRange() {
    return localStorage.getInt(graphTimeRange) ?? 30;
  }

  @override
  Future<bool> setGraphTimeRange(int value) async {
    return localStorage.setInt(graphTimeRange, value);
  }

  // Graph Tips Shown
  @override
  bool getGraphTipsShown() {
    return localStorage.getBool(graphTipsShown) ?? false;
  }

  @override
  Future<bool> setGraphTipsShown(bool value) async {
    return localStorage.setBool(graphTipsShown, value);
  }

  // Graph Y Axis
  @override
  PlayMetricType getGraphYAxis() {
    String timeRangeString = localStorage.getString(graphYAxis) ?? 'plays';

    if (timeRangeString == 'duration') return PlayMetricType.time;

    return PlayMetricType.plays;
  }

  @override
  Future<bool> setGraphYAxis(PlayMetricType value) async {
    return localStorage.setString(graphYAxis, value.apiValue());
  }

  // History Filter
  @override
  Map<String, bool> getHistoryFilter() {
    final String? value = localStorage.getString(historyFilter);

    return HistoryFilterHelper.normalize(value != null ? Map.castFrom(json.decode(value)) : {});
  }

  @override
  Future<bool> setHistoryFilter(Map<String, bool> map) {
    return localStorage.setString(historyFilter, json.encode(map));
  }

  // Home Page
  @override
  String getHomePage() {
    return localStorage.getString(homePage) ?? 'activity';
  }

  @override
  Future<bool> setHomePage(String value) {
    return localStorage.setString(homePage, value);
  }

  // Last App Version
  @override
  String getLastAppVersion() {
    return localStorage.getString(lastAppVersion) ?? '';
  }

  @override
  Future<bool> setLastAppVersion(String value) {
    return localStorage.setString(lastAppVersion, value);
  }

  // Last Read Announcement ID
  @override
  int getLastReadAnnouncementId() {
    return localStorage.getInt(lastReadAnnouncementId) ?? 0;
  }

  @override
  Future<bool> setLastReadAnnouncementId(int value) {
    return localStorage.setInt(lastReadAnnouncementId, value);
  }

  // Libraries Sort
  @override
  String getLibrariesSort() {
    return localStorage.getString(librariesSort) ?? 'section_name|asc';
  }

  @override
  Future<bool> setLibrariesSort(String value) {
    return localStorage.setString(librariesSort, value);
  }

  // Library Media Full Refresh
  @override
  bool getLibraryMediaFullRefresh() {
    return localStorage.getBool(libraryMediaFullRefresh) ?? true;
  }

  @override
  Future<bool> setLibraryMediaFullRefresh(bool value) {
    return localStorage.setBool(libraryMediaFullRefresh, value);
  }

  // Mask Sensitive Info
  @override
  bool getMaskSensitiveInfo() {
    return localStorage.getBool(maskSensitiveInfo) ?? false;
  }

  @override
  Future<bool> setMaskSensitiveInfo(bool value) {
    return localStorage.setBool(maskSensitiveInfo, value);
  }

  // Multiserver Activity
  @override
  bool getMultiserverActivity() {
    return localStorage.getBool(multiserverActivity) ?? false;
  }

  @override
  Future<bool> setMultiserverActivity(bool value) {
    return localStorage.setBool(multiserverActivity, value);
  }

  // Notifications Banner Dismissed
  @override
  bool getNotificationsBannerDismissed() {
    return localStorage.getBool(notificationsBannerDismissed) ?? false;
  }

  @override
  Future<bool> setNotificationsBannerDismissed(bool value) {
    return localStorage.setBool(notificationsBannerDismissed, value);
  }

  // Notifications Consented
  @override
  bool getNotificationsConsented() {
    return localStorage.getBool(notificationsConsented) ?? false;
  }

  @override
  Future<bool> setNotificationsConsented(bool value) {
    return localStorage.setBool(notificationsConsented, value);
  }

  // Last Registered Push Token
  @override
  String? getLastRegisteredPushToken(String tautulliId) {
    return localStorage.getString('$lastRegisteredPushTokenPrefix$tautulliId');
  }

  @override
  String? getLastRegisteredServerVersion(String tautulliId) {
    return localStorage.getString('$lastRegisteredServerVersionPrefix$tautulliId');
  }

  @override
  Future<bool> setLastRegisteredServerVersion(String tautulliId, String value) {
    return localStorage.setString('$lastRegisteredServerVersionPrefix$tautulliId', value);
  }

  // Recently Added Filter
  @override
  String getRecentlyAddedFilter() {
    return localStorage.getString(recentlyAddedFilter) ?? 'all';
  }

  @override
  Future<bool> setRecentlyAddedFilter(String value) {
    return localStorage.setString(recentlyAddedFilter, value);
  }

  // Refresh Rate
  @override
  int getRefreshRate() {
    return localStorage.getInt(refreshRate) ?? 0;
  }

  @override
  Future<bool> setRefreshRate(int value) {
    return localStorage.setInt(refreshRate, value);
  }

  // Registration Update Needed
  @override
  bool getRegistrationUpdateNeeded() {
    return localStorage.getBool(registrationUpdateNeeded) ?? false;
  }

  @override
  Future<bool> setRegistrationUpdateNeeded(bool value) {
    return localStorage.setBool(registrationUpdateNeeded, value);
  }

  // Secret
  @override
  bool getSecret() {
    return localStorage.getBool(secret) ?? false;
  }

  @override
  Future<bool> setSecret(bool value) {
    return localStorage.setBool(secret, value);
  }

  // Server Timeout
  @override
  int getServerTimeout() {
    return localStorage.getInt(serverTimeout) ?? 15;
  }

  @override
  Future<bool> setServerTimeout(int value) {
    return localStorage.setInt(serverTimeout, value);
  }

  // Show Archived Data
  @override
  bool getShowArchivedData() {
    return localStorage.getBool(showArchivedData) ?? false;
  }

  @override
  Future<bool> setShowArchivedData(bool value) {
    return localStorage.setBool(showArchivedData, value);
  }

  // Statistics Stat Type
  @override
  String getStatisticsStatType() {
    return localStorage.getString(statisticsStatType) ?? 'plays';
  }

  @override
  Future<bool> setStatisticsStatType(PlayMetricType value) {
    return localStorage.setString(statisticsStatType, value.apiValue());
  }

  // Statistics Time Range
  @override
  int getStatisticsTimeRange() {
    return localStorage.getInt(statisticsTimeRange) ?? 30;
  }

  @override
  Future<bool> setStatisticsTimeRange(int value) async {
    return localStorage.setInt(statisticsTimeRange, value);
  }

  // Theme
  @override
  ThemeType getTheme() {
    final storedTheme = localStorage.getString(theme) ?? 'tautulli';

    return Cast.castStringToThemeType(storedTheme);
  }

  @override
  Future<bool> setTheme(ThemeType themeType) {
    return localStorage.setString(theme, themeType.themeName());
  }

  // Theme Custom Color
  @override
  Color getThemeCustomColor() {
    return Color(
      localStorage.getInt(themeCustomColor) ?? 0xffebaf00,
    );
  }

  @override
  Future<bool> setThemeCustomColor(Color color) {
    return localStorage.setInt(themeCustomColor, color.toARGB32());
  }

  // Theme Enhancement
  @override
  ThemeEnhancementType getThemeEnhancement() {
    return Cast.castStringToThemeEnhancementType(
      localStorage.getString(themeEnhancement),
    );
  }

  @override
  Future<bool> setThemeEnhancement(ThemeEnhancementType themeEnhancementType) {
    return localStorage.setString(
      themeEnhancement,
      Cast.castThemeEnhancementTypeToString(themeEnhancementType),
    );
  }

  // Theme Use System Color
  @override
  bool getThemeUseSystemColor() {
    if (deviceInfo.platform == 'ios') return false;

    if (!defaultTargetPlatform.supportsAccentColor) return false;

    return localStorage.getBool(themeUseSystemColor) ?? true;
  }

  @override
  Future<bool> setThemeUseSystemColor(bool value) {
    return localStorage.setBool(themeUseSystemColor, value);
  }

  // Use Atkinson Hyperlegible Font
  @override
  bool getUseAtkinsonHyperlegible() {
    return localStorage.getBool(useAtkinsonHyperlegible) ?? false;
  }

  @override
  Future<bool> setUseAtkinsonHyperlegible(bool value) {
    return localStorage.setBool(useAtkinsonHyperlegible, value);
  }

  // Users Sort
  @override
  String getUsersSort() {
    return localStorage.getString(usersSort) ?? 'friendly_name|asc';
  }

  @override
  Future<bool> setUsersSort(String value) {
    return localStorage.setString(usersSort, value);
  }

  // Wizard Complete
  @override
  bool getWizardComplete() {
    return localStorage.getBool(wizardComplete) ?? false;
  }

  @override
  Future<bool> setWizardComplete(bool value) {
    return localStorage.setBool(wizardComplete, value);
  }
}
