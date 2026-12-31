import 'dart:ui';

import 'package:bloc/bloc.dart';

import '../../../../core/helpers/cache_helper.dart';
import '../../../../core/helpers/crash_reporting_helper.dart';
import '../../../../core/helpers/custom_header_helper.dart';
import '../../../../core/helpers/redaction_helper.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:quiver/strings.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

import '../../data/models/plex_info_model.dart';
import '../../data/models/tautulli_date_formats_model.dart';
import '../../../../core/database/data/models/server_model.dart';
import '../../../../core/manage_cache/manage_cache.dart';
import '../../../../core/types/app_style.dart';
import '../../../../core/types/play_metric_type.dart';
import '../../../../core/types/theme_enhancement_type.dart';
import '../../../../core/types/theme_type.dart';
import '../../../logging/domain/usecases/logging.dart';
import '../../data/models/app_settings_model.dart';
import '../../data/models/connection_address_model.dart';
import '../../data/models/custom_header_model.dart';
import '../../domain/usecases/settings.dart';

part 'settings_event.dart';
part 'settings_state.dart';

const ServerModel blankServer = ServerModel(
  sortIndex: -1,
  plexName: '',
  plexIdentifier: '',
  tautulliId: '',
  primaryConnectionAddress: '',
  primaryConnectionProtocol: '',
  primaryConnectionDomain: '',
  deviceToken: '',
  primaryActive: true,
  pushRegistered: false,
  plexPass: false,
  customHeaders: [],
);

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final Logging logging;
  final ManageCache manageCache;
  final Settings settings;

  SettingsBloc({
    required this.logging,
    required this.manageCache,
    required this.settings,
  }) : super(SettingsInitial()) {
    on<SettingsAddServer>((event, emit) => _onSettingsAddServer(event, emit));
    on<SettingsClearCache>((event, emit) => _onSettingsClearCache(event, emit));
    on<SettingsDeleteCustomHeader>(
      (event, emit) => _onSettingsDeleteCustomHeader(event, emit),
    );
    on<SettingsDeleteServer>(
      (event, emit) => _onSettingsDeleteServer(event, emit),
    );
    on<SettingsLoad>((event, emit) => _onSettingsLoad(event, emit));
    on<SettingsUpdateActiveServer>(
      (event, emit) => _onSettingsUpdateActiveServer(event, emit),
    );
    on<SettingsUpdateAppStyle>(
      (event, emit) => _onSettingsUpdateAppStyle(event, emit),
    );
    on<SettingsUpdateConnectionInfo>(
      (event, emit) => _onSettingsUpdateConnectionInfo(event, emit),
    );
    on<SettingsUpdateCustomHeaders>(
      (event, emit) => _onSettingsUpdateCustomHeaders(event, emit),
    );
    on<SettingsUpdateDisableImageBackgrounds>(
      (event, emit) => _onSettingsUpdateDisableImageBackgrounds(event, emit),
    );
    on<SettingsUpdateDoubleBackToExit>(
      (event, emit) => _onSettingsUpdateDoubleBackToExit(event, emit),
    );
    on<SettingsUpdateGraphTimeRange>(
      (event, emit) => _onSettingsUpdateGraphTimeRange(event, emit),
    );
    on<SettingsUpdateGraphTipsShown>(
      (event, emit) => _onSettingsUpdateGraphTipsShown(event, emit),
    );
    on<SettingsUpdateGraphYAxis>(
      (event, emit) => _onSettingsUpdateGraphYAxis(event, emit),
    );
    on<SettingsUpdateHistoryFilter>(
      (event, emit) => _onSettingsUpdateHistoryFilter(event, emit),
    );
    on<SettingsUpdateHomePage>(
      (event, emit) => _onSettingsUpdateHomePage(event, emit),
    );
    on<SettingsUpdateLibrariesSort>(
      (event, emit) => _onSettingsUpdateLibrariesSort(event, emit),
    );
    on<SettingsUpdateLibraryMediaFullRefresh>(
      (event, emit) => _onSettingsUpdateLibraryMediaFullRefresh(event, emit),
    );
    on<SettingsUpdateCrashReporting>(
      (event, emit) => _onSettingsUpdateCrashReporting(event, emit),
    );
    on<SettingsUpdateMaskSensitiveInfo>(
      (event, emit) => _onSettingsUpdateMaskSensitiveInfo(event, emit),
    );
    on<SettingsUpdateMultiserverActivity>(
      (event, emit) => _onSettingsUpdateMultiserverActivity(event, emit),
    );
    on<SettingsUpdateNotificationsConsented>(
      (event, emit) => _onSettingsUpdateNotificationsConsented(event, emit),
    );
    on<SettingsUpdateNotificationsBannerDismiss>(
      (event, emit) => _onSettingsUpdateNotificationsBannerDismiss(event, emit),
    );
    on<SettingsUpdatePrimaryActive>(
      (event, emit) => _onSettingsUpdatePrimaryActive(event, emit),
    );
    on<SettingsUpdateRecentlyAddedFilter>(
      (event, emit) => _onSettingsUpdateRecentlyAddedFilter(event, emit),
    );
    on<SettingsUpdateRefreshRate>(
      (event, emit) => _onSettingsUpdateRefreshRate(event, emit),
    );
    on<SettingsUpdateSecret>(
      (event, emit) => _onSettingsUpdateSecret(event, emit),
    );
    on<SettingsUpdateServer>(
      (event, emit) => _onSettingsUpdateServer(event, emit),
    );
    on<SettingsUpdateServerPlexAndTautulliInfo>(
      (event, emit) => _onSettingsUpdateServerPlexAndTautulliInfo(event, emit),
    );
    on<SettingsUpdateServerSort>(
      (event, emit) => _onSettingsUpdateServerSort(event, emit),
    );
    on<SettingsUpdateServerTimeout>(
      (event, emit) => _onSettingsUpdateServerTimeout(event, emit),
    );
    on<SettingsUpdateShowArchivedData>(
      (event, emit) => _onSettingsUpdateShowArchivedData(event, emit),
    );
    on<SettingsUpdateStatisticsStatType>(
      (event, emit) => _onSettingsUpdateStatisticsStatType(event, emit),
    );
    on<SettingsUpdateStatisticsTimeRange>(
      (event, emit) => _onSettingsUpdateStatisticsTimeRange(event, emit),
    );
    on<SettingsUpdateStoreVersion>(
      (event, emit) => _onSettingsUpdateStoreVersion(event, emit),
    );
    on<SettingsUpdateTheme>(
      (event, emit) => _onSettingsUpdateTheme(event, emit),
    );
    on<SettingsUpdateThemeCustomColor>(
      (event, emit) => _onSettingsUpdateThemeCustomColor(event, emit),
    );
    on<SettingsUpdateThemeEnhancement>(
      (event, emit) => _onSettingsUpdateThemeEnhancement(event, emit),
    );
    on<SettingsUpdateThemeUseSystemColor>(
      (event, emit) => _onSettingsUpdateThemeUseSystemColor(event, emit),
    );
    on<SettingsUpdateUseAtkinsonHyperlegible>(
      (event, emit) => _onSettingsUpdateUseAtkinsonHyperlegible(event, emit),
    );
    on<SettingsUpdateUsersSort>(
      (event, emit) => _onSettingsUpdateUsersSort(event, emit),
    );
    on<SettingsUpdateWizardComplete>(
      (event, emit) => _onSettingsUpdateWizardComplete(event, emit),
    );
  }

  void _onSettingsAddServer(
    SettingsAddServer event,
    Emitter<SettingsState> emit,
  ) async {
    SettingsSuccess currentState = state as SettingsSuccess;

    final ConnectionAddressModel primaryConnectionAddress = ConnectionAddressModel.fromConnectionAddress(
      primary: true,
      connectionAddress: event.primaryConnectionAddress,
    );

    ConnectionAddressModel secondaryConnectionAddress = const ConnectionAddressModel(primary: false);
    if (isNotBlank(event.secondaryConnectionAddress)) {
      secondaryConnectionAddress = ConnectionAddressModel.fromConnectionAddress(
        primary: false,
        connectionAddress: event.secondaryConnectionAddress!,
      );
    }

    ServerModel server = ServerModel(
      sortIndex: currentState.serverList.length,
      plexName: event.plexName,
      plexIdentifier: event.plexIdentifier,
      tautulliId: event.tautulliId,
      primaryConnectionAddress: primaryConnectionAddress.address!,
      primaryConnectionProtocol: primaryConnectionAddress.protocol?.toShortString() ?? 'http',
      primaryConnectionDomain: primaryConnectionAddress.domain!,
      primaryConnectionPath: primaryConnectionAddress.path,
      secondaryConnectionAddress: secondaryConnectionAddress.address,
      secondaryConnectionProtocol: secondaryConnectionAddress.protocol?.toShortString(),
      secondaryConnectionDomain: secondaryConnectionAddress.domain,
      secondaryConnectionPath: secondaryConnectionAddress.path,
      deviceToken: event.deviceToken,
      primaryActive: true,
      pushRegistered: event.pushRegistered,
      plexPass: event.plexPass,
      customHeaders: event.customHeaders ?? [],
    );

    final serverId = await settings.addServer(server);

    logging.info(
      "Settings :: Added server '${event.plexName}'",
    );

    server = server.copyWith(id: serverId);

    List<ServerModel> updatedList = [...currentState.serverList];

    // If server list is empty when adding a new server set the sever to active
    if (updatedList.isEmpty) {
      await settings.setActiveServerId(server.tautulliId);
      logging.debug("Settings :: Active server set to '${server.plexName}'");

      currentState = currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(
          activeServer: server,
        ),
      );

      emit(
        currentState,
      );
    }

    updatedList.add(server);

    if (updatedList.length > 1) {
      updatedList.sort((a, b) => a.sortIndex.compareTo(b.sortIndex));
    }

    emit(
      currentState.copyWith(serverList: updatedList),
    );

    _updateServerInfo(server: server);
  }

  void _onSettingsClearCache(
    SettingsClearCache event,
    Emitter<SettingsState> emit,
  ) async {
    manageCache.clearCache();
    logging.info(
      'Settings :: App image cache cleared',
    );
  }

  void _onSettingsDeleteCustomHeader(
    SettingsDeleteCustomHeader event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    final int index = currentState.serverList.indexWhere(
      (server) => server.tautulliId == event.tautulliId,
    );

    if (index == -1) {
      logging.warning('Settings :: No server found with id ${event.tautulliId}, skipping header delete');
      return;
    }

    List<ServerModel> updatedList = [...currentState.serverList];

    List<CustomHeaderModel> customHeaders = [...updatedList[index].customHeaders];

    customHeaders.removeWhere((header) => header.key == event.title);

    await settings.updateCustomHeaders(
      tautulliId: event.tautulliId,
      headers: customHeaders,
    );

    logging.info("Settings :: Removed '${event.title}' header");

    updatedList[index] = currentState.serverList[index].copyWith(
      customHeaders: customHeaders,
    );
    emit(
      currentState.copyWith(serverList: updatedList),
    );
  }

  void _onSettingsDeleteServer(
    SettingsDeleteServer event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    List<ServerModel> updatedList = [...currentState.serverList];

    final int index = updatedList.indexWhere(
      (server) => server.id == event.id,
    );

    if (index == -1) {
      // Absent from state, but the row can still exist — delete it rather than
      // orphan it, or it reappears on the next load.
      logging.warning('Settings :: No server with id ${event.id} in state, deleting from the database only');
      await settings.deleteServer(event.id);
      return;
    }

    updatedList.removeAt(index);

    // Renumbered the way deleteServer renumbers the rows, so a server added later
    // in this session is not sorted against indices the database no longer holds.
    updatedList = [for (final (i, server) in updatedList.indexed) server.copyWith(sortIndex: i)];

    AppSettingsModel appSettings = currentState.appSettings;

    // If server list is empty store empty string for activeServerId.

    // Else if the active server is being removed set the first server in
    // updatedList to be active.
    if (updatedList.isEmpty) {
      logging.debug(
        'Settings :: Last server has been deleted, clearing active server',
      );
      await settings.setActiveServerId('');
      appSettings = appSettings.copyWith(activeServer: blankServer);
    } else if (currentState.appSettings.activeServer.id == event.id) {
      logging.debug(
        "Settings :: Active server has been deleted, setting '${updatedList[0].plexName}' as active server",
      );
      await settings.setActiveServerId(updatedList[0].tautulliId);
      appSettings = appSettings.copyWith(activeServer: updatedList[0]);
    }

    await settings.deleteServer(event.id);

    logging.info("Settings :: Deleted server '${event.plexName}'");

    emit(
      currentState.copyWith(serverList: updatedList, appSettings: appSettings),
    );
  }

  void _onSettingsLoad(
    SettingsLoad event,
    Emitter<SettingsState> emit,
  ) async {
    // Any state but SettingsSuccess removes the app's Navigator, so a reload keeps the loaded settings.
    final bool reload = state is SettingsSuccess;

    if (!reload) emit(SettingsInProgress());

    try {
      // Fetch settings
      final List<ServerModel> serverList = await settings.getAllServers();
      final String activeServerId = settings.getActiveServerId();

      // The saved ID can be blank, or belong to a server that getAllServers skipped as unreadable.
      final ServerModel activeServer = serverList.firstWhere(
        (server) => server.tautulliId == activeServerId,
        orElse: () => serverList.firstOrNull ?? blankServer,
      );

      if (activeServerId != '' && activeServer.tautulliId != activeServerId && !reload) {
        logging.warning('Settings :: Saved active server not found');
        FirebaseCrashlytics.instance.recordError(
          'Saved active server not found (${serverList.length} other servers loaded)',
          StackTrace.current,
          fatal: false,
        );
      }

      if (serverList.isNotEmpty && activeServer.tautulliId != activeServerId) {
        await settings.setActiveServerId(activeServer.tautulliId);
        logging.debug(
          "Settings :: No active server, setting '${activeServer.plexName}' to active",
        );
      }

      final AppSettingsModel appSettings = AppSettingsModel(
        activeServer: activeServer,
        appStyle: settings.getAppStyle(),
        appUpdateAvailable: await settings.getAppUpdateAvailable(),
        crashReporting: settings.getCrashReporting(),
        disableImageBackgrounds: settings.getDisableImageBackgrounds(),
        doubleBackToExit: settings.getDoubleBackToExit(),
        graphTimeRange: settings.getGraphTimeRange(),
        graphTipsShown: settings.getGraphTipsShown(),
        graphYAxis: settings.getGraphYAxis(),
        historyFilter: settings.getHistoryFilter(),
        homePage: settings.getHomePage(),
        librariesSort: settings.getLibrariesSort(),
        libraryMediaFullRefresh: settings.getLibraryMediaFullRefresh(),
        maskSensitiveInfo: settings.getMaskSensitiveInfo(),
        multiserverActivity: settings.getMultiserverActivity(),
        notificationsBannerDismissed: settings.getNotificationsBannerDismissed(),
        notificationsConsented: settings.getNotificationsConsented(),
        patch: await ShorebirdUpdater().readCurrentPatch().then((currentPatch) {
          return currentPatch?.number;
        }),
        recentlyAddedFilter: settings.getRecentlyAddedFilter(),
        refreshRate: settings.getRefreshRate(),
        secret: settings.getSecret(),
        serverTimeout: settings.getServerTimeout(),
        showArchivedData: settings.getShowArchivedData(),
        statisticsStatType: settings.getStatisticsStatType(),
        statisticsTimeRange: settings.getStatisticsTimeRange(),
        theme: settings.getTheme(),
        themeCustomColor: settings.getThemeCustomColor(),
        themeEnhancement: settings.getThemeEnhancement(),
        themeUseSystemColor: settings.getThemeUseSystemColor(),
        useAtkinsonHyperlegible: settings.getUseAtkinsonHyperlegible(),
        usersSort: settings.getUsersSort(),
        wizardComplete: settings.getWizardComplete(),
      );

      emit(
        SettingsSuccess(
          serverList: serverList,
          appSettings: appSettings,
        ),
      );

      if (event.updateServerInfo) {
        for (ServerModel server in serverList) {
          _updateServerInfo(server: server);
        }
      }
    } catch (e, stack) {
      logging.info(
        'Settings :: Failed to load settings [$e]',
      );

      if (reload) return;

      emit(SettingsFailure());
      FirebaseCrashlytics.instance.recordError(
        '${redactSensitive('$e')} (loading settings at launch)',
        stack,
        fatal: false,
      );
    }
  }

  void _onSettingsUpdateActiveServer(
    SettingsUpdateActiveServer event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setActiveServerId(event.activeServer.tautulliId);
    logging.debug(
      "Settings :: Active server changed to '${event.activeServer.plexName}'",
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(activeServer: event.activeServer),
      ),
    );
  }

  void _onSettingsUpdateConnectionInfo(
    SettingsUpdateConnectionInfo event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    final ConnectionAddressModel connectionAddress = ConnectionAddressModel.fromConnectionAddress(
      primary: event.primary,
      connectionAddress: event.connectionAddress,
    );

    await settings.updateConnectionInfo(
      id: event.server.id!,
      connectionAddress: connectionAddress,
    );

    final int index = currentState.serverList.indexWhere(
      (oldServer) => oldServer.id == event.server.id,
    );

    // The connection info is already written to the database above, so a missing
    // server here means the DB and the state have diverged.
    if (index == -1) {
      logging.warning('Settings :: No server found with id ${event.server.id}, connection info not applied to state');
      return;
    }

    List<ServerModel> updatedList = [...currentState.serverList];

    if (event.primary) {
      updatedList[index] = currentState.serverList[index].copyWith(
        primaryConnectionAddress: connectionAddress.address,
        primaryConnectionProtocol: connectionAddress.protocol?.toShortString(),
        primaryConnectionDomain: connectionAddress.domain,
        primaryConnectionPath: connectionAddress.path,
      );
    } else {
      bool? newPrimaryActive;
      if (isEmpty(connectionAddress.address) && currentState.serverList[index].primaryActive != true) {
        newPrimaryActive = true;
        await settings.updatePrimaryActive(
          tautulliId: event.server.tautulliId,
          primaryActive: true,
        );
      }

      updatedList[index] = currentState.serverList[index].copyWith(
        secondaryConnectionAddress: connectionAddress.address,
        secondaryConnectionProtocol: connectionAddress.protocol?.toShortString(),
        secondaryConnectionDomain: connectionAddress.domain,
        secondaryConnectionPath: connectionAddress.path,
        primaryActive: newPrimaryActive,
      );
    }

    emit(
      currentState.copyWith(serverList: updatedList),
    );
  }

  void _onSettingsUpdateCustomHeaders(
    SettingsUpdateCustomHeaders event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    final int index = currentState.serverList.indexWhere(
      (server) => server.tautulliId == event.tautulliId,
    );

    if (index == -1) {
      logging.warning('Settings :: No server found with id ${event.tautulliId}, skipping header update');
      return;
    }

    List<ServerModel> updatedList = [...currentState.serverList];

    final result = applyCustomHeaderUpdate(
      headers: updatedList[index].customHeaders,
      basicAuth: event.basicAuth,
      title: event.title,
      subtitle: event.subtitle,
      previousTitle: event.previousTitle,
    );

    await settings.updateCustomHeaders(
      tautulliId: event.tautulliId,
      headers: result.headers,
    );

    logging.info('Settings :: ${result.logMessage}');

    updatedList[index] = currentState.serverList[index].copyWith(
      customHeaders: result.headers,
    );

    emit(
      currentState.copyWith(serverList: updatedList),
    );
  }

  void _onSettingsUpdateDisableImageBackgrounds(
    SettingsUpdateDisableImageBackgrounds event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setDisableImageBackgrounds(event.disableImageBackgrounds);
    logging.info(
      'Settings :: Disable Image Backgrounds set to ${event.disableImageBackgrounds}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(
          disableImageBackgrounds: event.disableImageBackgrounds,
        ),
      ),
    );
  }

  void _onSettingsUpdateDoubleBackToExit(
    SettingsUpdateDoubleBackToExit event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setDoubleBackToExit(event.doubleBackToExit);
    logging.info(
      'Settings :: Double Back To Exit set to ${event.doubleBackToExit}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(doubleBackToExit: event.doubleBackToExit),
      ),
    );
  }

  void _onSettingsUpdateAppStyle(
    SettingsUpdateAppStyle event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setAppStyle(event.appStyle);
    logging.debug(
      "Settings :: App Style changed to '${event.appStyle}'",
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(appStyle: event.appStyle),
      ),
    );
  }

  void _onSettingsUpdateGraphTimeRange(
    SettingsUpdateGraphTimeRange event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setGraphTimeRange(event.graphTimeRange);
    logging.info(
      'Settings :: Graph Time Range set to ${event.graphTimeRange}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(graphTimeRange: event.graphTimeRange),
      ),
    );
  }

  void _onSettingsUpdateGraphTipsShown(
    SettingsUpdateGraphTipsShown event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setGraphTipsShown(event.graphTipsShown);
    logging.info(
      'Settings :: Graph Tips Shown set to ${event.graphTipsShown}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(graphTipsShown: event.graphTipsShown),
      ),
    );
  }

  void _onSettingsUpdateGraphYAxis(
    SettingsUpdateGraphYAxis event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setGraphYAxis(event.graphYAxis);
    logging.info(
      'Settings :: Graph Y Axis set to ${event.graphYAxis}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(graphYAxis: event.graphYAxis),
      ),
    );
  }

  void _onSettingsUpdateHistoryFilter(
    SettingsUpdateHistoryFilter event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setHistoryFilter(event.map);
    logging.info(
      'Settings :: History Filter set to ${event.map}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(historyFilter: event.map),
      ),
    );
  }

  void _onSettingsUpdateHomePage(
    SettingsUpdateHomePage event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setHomePage(event.homePage);
    logging.info(
      'Settings :: Home Page set to ${event.homePage}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(homePage: event.homePage),
      ),
    );
  }

  void _onSettingsUpdateLibrariesSort(
    SettingsUpdateLibrariesSort event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setLibrariesSort(event.librariesSort);
    logging.info(
      'Settings :: Libraries Sort set to ${event.librariesSort}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(
          librariesSort: event.librariesSort,
        ),
      ),
    );
  }

  void _onSettingsUpdateLibraryMediaFullRefresh(
    SettingsUpdateLibraryMediaFullRefresh event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setLibraryMediaFullRefresh(event.libraryMediaFullRefresh);
    logging.info(
      'Settings :: Library Media Full Refresh set to ${event.libraryMediaFullRefresh}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(libraryMediaFullRefresh: event.libraryMediaFullRefresh),
      ),
    );
  }

  void _onSettingsUpdateCrashReporting(
    SettingsUpdateCrashReporting event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setCrashReporting(event.crashReporting);
    if (!event.crashReporting) await applyCrashReporting(false);
    logging.info(
      'Settings :: Crash Reporting set to ${event.crashReporting}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(crashReporting: event.crashReporting),
      ),
    );
  }

  void _onSettingsUpdateMaskSensitiveInfo(
    SettingsUpdateMaskSensitiveInfo event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setMaskSensitiveInfo(event.maskSensitiveInfo);
    logging.info(
      'Settings :: Mask Sensitive Info set to ${event.maskSensitiveInfo}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(maskSensitiveInfo: event.maskSensitiveInfo),
      ),
    );
  }

  void _onSettingsUpdateMultiserverActivity(
    SettingsUpdateMultiserverActivity event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setMultiserverActivity(event.multiserverActivity);
    logging.info(
      'Settings :: Multiserver Activity set to ${event.multiserverActivity}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(multiserverActivity: event.multiserverActivity),
      ),
    );
  }

  void _onSettingsUpdateNotificationsConsented(
    SettingsUpdateNotificationsConsented event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setNotificationsConsented(event.consented);

    // Logging handled by PushPrivacyBloc

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(notificationsConsented: event.consented),
      ),
    );
  }

  void _onSettingsUpdateNotificationsBannerDismiss(
    SettingsUpdateNotificationsBannerDismiss event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setNotificationsBannerDismissed(event.dismiss);
    if (event.dismiss) {
      logging.info(
        'Settings :: Notifications Banner Dismissed',
      );
    }

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(notificationsBannerDismissed: event.dismiss),
      ),
    );
  }

  void _onSettingsUpdatePrimaryActive(
    SettingsUpdatePrimaryActive event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    final int index = currentState.serverList.indexWhere(
      (oldServer) => oldServer.tautulliId == event.tautulliId,
    );

    if (index == -1) return;

    // Only update primary active if new value is different
    if (currentState.serverList[index].primaryActive != event.primaryActive) {
      await settings.updatePrimaryActive(
        tautulliId: event.tautulliId,
        primaryActive: event.primaryActive,
      );

      List<ServerModel> updatedList = [...currentState.serverList];

      updatedList[index] = currentState.serverList[index].copyWith(
        primaryActive: event.primaryActive,
      );

      emit(
        currentState.copyWith(serverList: updatedList),
      );
    }
  }

  void _onSettingsUpdateRecentlyAddedFilter(
    SettingsUpdateRecentlyAddedFilter event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setRecentlyAddedFilter(event.recentlyAddedFilter);
    logging.info(
      'Settings :: Recently Added Filter set to ${event.recentlyAddedFilter}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(
          recentlyAddedFilter: event.recentlyAddedFilter,
        ),
      ),
    );
  }

  void _onSettingsUpdateRefreshRate(
    SettingsUpdateRefreshRate event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setRefreshRate(event.refreshRate);
    logging.info(
      'Settings :: Activity Refresh Rate set to ${event.refreshRate}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(
          refreshRate: event.refreshRate,
        ),
      ),
    );
  }

  void _onSettingsUpdateSecret(
    SettingsUpdateSecret event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setSecret(event.secret);
    logging.info(
      'What is a man? A miserable little pile of secrets.',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(
          secret: event.secret,
        ),
      ),
    );
  }

  void _onSettingsUpdateServer(
    SettingsUpdateServer event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    logging.info(
      "Settings :: Updating server details for '${event.plexName}'",
    );

    final ConnectionAddressModel primaryConnectionAddress = ConnectionAddressModel.fromConnectionAddress(
      primary: true,
      connectionAddress: event.primaryConnectionAddress,
    );

    final ConnectionAddressModel secondaryConnectionAddress = ConnectionAddressModel.fromConnectionAddress(
      primary: false,
      connectionAddress: event.secondaryConnectionAddress,
    );

    List<ServerModel> updatedList = [...currentState.serverList];

    final int index = currentState.serverList.indexWhere(
      (server) => server.id == event.id,
    );

    if (index == -1) {
      logging.warning('Settings :: No server found with id ${event.id}, skipping update');
      return;
    }

    updatedList[index] = currentState.serverList[index].copyWith(
      id: event.id,
      sortIndex: event.sortIndex,
      primaryConnectionAddress: primaryConnectionAddress.address,
      primaryConnectionProtocol: primaryConnectionAddress.protocol?.toShortString(),
      primaryConnectionDomain: primaryConnectionAddress.domain,
      primaryConnectionPath: primaryConnectionAddress.path,
      secondaryConnectionAddress: secondaryConnectionAddress.address,
      secondaryConnectionProtocol: secondaryConnectionAddress.protocol != null
          ? secondaryConnectionAddress.protocol!.toShortString()
          : '',
      secondaryConnectionDomain: secondaryConnectionAddress.domain,
      secondaryConnectionPath: secondaryConnectionAddress.path,
      deviceToken: event.deviceToken,
      tautulliId: event.tautulliId,
      plexName: event.plexName,
      plexIdentifier: event.plexIdentifier,
      primaryActive: true,
      pushRegistered: event.pushRegistered,
      plexPass: event.plexPass,
      dateFormat: event.dateFormat,
      timeFormat: event.timeFormat,
      customHeaders: event.customHeaders,
    );

    await settings.updateServer(updatedList[index]);

    emit(
      currentState.copyWith(serverList: updatedList),
    );
  }

  void _onSettingsUpdateServerPlexAndTautulliInfo(
    SettingsUpdateServerPlexAndTautulliInfo event,
    Emitter<SettingsState> emit,
  ) async {
    final info = event.serverModel;

    // Only the refreshed values are written: the rest of serverModel was read
    // before the fetch, and writing it back would revert anything changed while
    // the fetch ran, such as an edit, a failover or a push registration.
    await settings.updatePlexAndTautulliInfo(info);

    // Read after the write, so a state emitted during it is not overwritten. A
    // reload in progress re-reads the database instead.
    final currentState = state;
    if (currentState is! SettingsSuccess) return;

    final int index = currentState.serverList.indexWhere(
      (server) => server.tautulliId == info.tautulliId,
    );

    // The server may have been removed while the Plex/Tautulli info fetch was
    // in flight (e.g. deleted by the user); skip rather than indexing at -1.
    if (index == -1) return;

    List<ServerModel> updatedList = [...currentState.serverList];

    updatedList[index] = currentState.serverList[index].copyWith(
      plexName: info.plexName,
      plexIdentifier: info.plexIdentifier,
      plexPass: info.plexPass,
      dateFormat: info.dateFormat,
      timeFormat: info.timeFormat,
    );

    emit(
      currentState.copyWith(serverList: updatedList),
    );
  }

  void _onSettingsUpdateServerSort(
    SettingsUpdateServerSort event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    List<ServerModel> updatedServerList = [...currentState.serverList];
    ServerModel movedServer = updatedServerList.removeAt(event.oldIndex);
    updatedServerList.insert(event.newIndex, movedServer);

    emit(
      currentState.copyWith(serverList: updatedServerList),
    );

    await settings.updateServerSort(
      serverId: event.serverId,
      newIndex: event.newIndex,
    );

    // Get Servers with updated sorts to keep state accurate
    updatedServerList = await settings.getAllServers();
    emit(
      currentState.copyWith(serverList: updatedServerList),
    );

    logging.info('Settings :: Updated server sort');
  }

  void _onSettingsUpdateServerTimeout(
    SettingsUpdateServerTimeout event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setServerTimeout(event.timeout);
    logging.info(
      'Settings :: Server Timeout set to ${event.timeout}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(
          serverTimeout: event.timeout,
        ),
      ),
    );
  }

  void _onSettingsUpdateShowArchivedData(
    SettingsUpdateShowArchivedData event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setShowArchivedData(event.showArchivedData);
    logging.info(
      'Settings :: Show Archived Data set to ${event.showArchivedData}',
    );

    clearArchivableCaches();

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(showArchivedData: event.showArchivedData),
      ),
    );
  }

  void _updateServerInfo({
    required ServerModel server,
  }) async {
    String? plexName;
    String? plexIdentifier;
    bool? plexPass;
    String? dateFormat;
    String? timeFormat;

    final failureOrPlexInfo = await settings.getPlexInfo(server.tautulliId);
    final failureOrDateFormats = await settings.getDateFormats(
      server.tautulliId,
    );

    failureOrPlexInfo.fold(
      (failure) {
        logging.error(
          'Settings: Failed to fetch updated Plex info for ${server.plexName}',
        );
      },
      (response) {
        add(
          SettingsUpdatePrimaryActive(
            tautulliId: server.tautulliId,
            primaryActive: response.value2,
          ),
        );

        final PlexInfoModel results = response.value1;

        plexName = results.pmsName;
        plexIdentifier = results.pmsIdentifier;
        plexPass = results.pmsPlexpass;
      },
    );

    failureOrDateFormats.fold(
      (failure) {
        logging.error(
          'Settings: Failed to fetch updated date formats for ${server.plexName}',
        );
      },
      (response) {
        add(
          SettingsUpdatePrimaryActive(
            tautulliId: server.tautulliId,
            primaryActive: response.value2,
          ),
        );

        final TautulliDateFormatsModel results = response.value1;

        dateFormat = results.dateFormat;
        timeFormat = results.timeFormat;
      },
    );

    // All five values are written together, so both fetches must succeed. A
    // failed one leaves its fields at what was read before the fetch (copyWith
    // keeps a null), and writing those back could revert a change made
    // meanwhile, such as a re-registration. The next refresh tries again.
    if (failureOrPlexInfo.isLeft() || failureOrDateFormats.isLeft()) return;

    ServerModel updatedServer = server.copyWith(
      plexName: plexName,
      plexIdentifier: plexIdentifier,
      plexPass: plexPass,
      dateFormat: dateFormat,
      timeFormat: timeFormat,
    );

    if (server != updatedServer) {
      logging.info(
        'Settings :: Updating Plex and Tautulli details for ${updatedServer.plexName}',
      );
      add(
        SettingsUpdateServerPlexAndTautulliInfo(serverModel: updatedServer),
      );
    }
  }

  void _onSettingsUpdateStatisticsStatType(
    SettingsUpdateStatisticsStatType event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setStatisticsStatType(event.statisticsStatType);
    logging.info(
      'Settings :: Statistics Stat Type set to ${event.statisticsStatType}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(statisticsStatType: event.statisticsStatType),
      ),
    );
  }

  void _onSettingsUpdateStatisticsTimeRange(
    SettingsUpdateStatisticsTimeRange event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setStatisticsTimeRange(event.statisticsTimeRange);
    logging.info(
      'Settings :: Statistics Time Range set to ${event.statisticsTimeRange}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(statisticsTimeRange: event.statisticsTimeRange),
      ),
    );
  }

  void _onSettingsUpdateStoreVersion(
    SettingsUpdateStoreVersion event,
    Emitter<SettingsState> emit,
  ) async {
    await settings.setStoreVersion(event.storeVersion);
    final appUpdateAvailable = await settings.getAppUpdateAvailable();

    final currentState = state as SettingsSuccess;

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(appUpdateAvailable: appUpdateAvailable),
      ),
    );
  }

  void _onSettingsUpdateTheme(
    SettingsUpdateTheme event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setTheme(event.themeType);
    logging.info(
      'Settings :: Theme set to ${event.themeType.themeName()}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(
          theme: event.themeType,
        ),
      ),
    );
  }

  void _onSettingsUpdateThemeCustomColor(
    SettingsUpdateThemeCustomColor event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setThemeCustomColor(event.color);
    logging.info(
      'Settings :: Theme Custom Color set to ${event.color}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(
          themeCustomColor: event.color,
        ),
      ),
    );
  }

  void _onSettingsUpdateThemeEnhancement(
    SettingsUpdateThemeEnhancement event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setThemeEnhancement(event.themeEnhancementType);
    logging.info(
      'Settings :: Theme Enhancement set to ${event.themeEnhancementType.name()}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(
          themeEnhancement: event.themeEnhancementType,
        ),
      ),
    );
  }

  void _onSettingsUpdateThemeUseSystemColor(
    SettingsUpdateThemeUseSystemColor event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setThemeUseSystemColor(event.useSystemColor);
    logging.info(
      'Settings :: Theme System Color set to ${event.useSystemColor}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(
          themeUseSystemColor: event.useSystemColor,
        ),
      ),
    );
  }

  void _onSettingsUpdateUseAtkinsonHyperlegible(
    SettingsUpdateUseAtkinsonHyperlegible event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setUseAtkinsonHyperlegible(event.useAtkinsonHyperlegible);
    logging.info(
      'Settings :: Use Atkinson Hyperlegible Font set to ${event.useAtkinsonHyperlegible}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(
          useAtkinsonHyperlegible: event.useAtkinsonHyperlegible,
        ),
      ),
    );
  }

  void _onSettingsUpdateUsersSort(
    SettingsUpdateUsersSort event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setUsersSort(event.usersSort);
    logging.info(
      'Settings :: Users Sort set to ${event.usersSort}',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(
          usersSort: event.usersSort,
        ),
      ),
    );
  }

  void _onSettingsUpdateWizardComplete(
    SettingsUpdateWizardComplete event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state as SettingsSuccess;

    await settings.setWizardComplete(event.wizardComplete);
    logging.info(
      'Settings :: Wizard complete',
    );

    emit(
      currentState.copyWith(
        appSettings: currentState.appSettings.copyWith(
          wizardComplete: event.wizardComplete,
        ),
      ),
    );
  }
}
