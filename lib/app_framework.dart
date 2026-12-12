import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_theme/system_theme.dart';

import 'core/device_layout/device_layout.dart';
import 'core/global_keys/global_keys.dart';
import 'core/helpers/navigator_helper.dart';
import 'core/helpers/theme_helper.dart';
import 'core/types/app_style.dart';
import 'core/types/theme_enhancement_type.dart';
import 'core/types/theme_type.dart';
import 'core/widgets/base/locale_rebuilder.dart';
import 'core/widgets/cupertino/cupertino_style_settings_not_loaded.dart';
import 'core/widgets/cupertino/cupertino_style_tab_scaffold.dart';
import 'core/widgets/material/material_style_settings_not_loaded.dart';
import 'dependency_injection.dart' as di;
import 'features/activity/presentation/pages/cupertino/cupertino_style_activity_page.dart';
import 'features/activity/presentation/pages/material/material_style_activity_page.dart';
import 'features/announcements/presentation/pages/cupertino/cupertino_style_announcements_page.dart';
import 'features/announcements/presentation/pages/material/material_style_announcements_page.dart';
import 'features/changelog/presentation/pages/cupertino/cupertino_style_changelog_page.dart';
import 'features/changelog/presentation/pages/material/material_style_changelog_page.dart';
import 'features/donate/presentation/pages/cupertino/cupertino_style_donate_page.dart';
import 'features/donate/presentation/pages/material/material_style_donate_page.dart';
import 'features/graphs/presentation/pages/cupertino/cupertino_style_graphs_page.dart';
import 'features/graphs/presentation/pages/material/material_style_graphs_page.dart';
import 'features/history/presentation/pages/cupertino/cupertino_style_history_page.dart';
import 'features/history/presentation/pages/material/material_style_history_page.dart';
import 'features/libraries/presentation/pages/cupertino/cupertino_style_libraries_page.dart';
import 'features/libraries/presentation/pages/material/material_style_libraries_page.dart';
import 'features/logging/domain/usecases/logging.dart';
import 'features/push/presentation/pages/cupertino/cupertino_style_notifications_privacy_page.dart';
import 'features/push/presentation/pages/material/material_style_notifications_privacy_page.dart';
import 'features/recently_added/presentation/pages/cupertino/cupertino_style_recently_added_page.dart';
import 'features/recently_added/presentation/pages/material/material_style_recently_added_page.dart';
import 'features/settings/domain/usecases/settings.dart';
import 'features/settings/presentation/bloc/settings_bloc.dart';
import 'features/settings/presentation/pages/cupertino/cupertino_style_settings_page.dart';
import 'features/settings/presentation/pages/material/material_style_settings_page.dart';
import 'features/statistics/presentation/pages/cupertino/cupertino_style_statistics_page.dart';
import 'features/statistics/presentation/pages/material/material_style_statistics_page.dart';
import 'features/translation/presentation/pages/cupertino/cupertino_style_help_translate_page.dart';
import 'features/translation/presentation/pages/material/material_style_help_translate_page.dart';
import 'features/users/presentation/pages/cupertino/cupertino_style_users_page.dart';
import 'features/users/presentation/pages/material/material_style_users_page.dart';
import 'features/wizard/presentation/pages/cupertino/cupertino_style_wizard_page.dart';
import 'features/wizard/presentation/pages/material/material_style_wizard_page.dart';

Map<String, Widget Function(BuildContext)> materialRoutes = {
  MaterialStyleActivityPage.routeName: (_) => const MaterialStyleActivityPage(),
  MaterialStyleAnnouncementsPage.routeName: (_) => const MaterialStyleAnnouncementsPage(),
  MaterialStyleChangelogPage.routeName: (_) => const MaterialStyleChangelogPage(),
  MaterialStyleDonatePage.routeName: (_) => const MaterialStyleDonatePage(),
  MaterialStyleGraphsPage.routeName: (_) => const MaterialStyleGraphsPage(),
  MaterialStyleHistoryPage.routeName: (_) => const MaterialStyleHistoryPage(),
  MaterialStyleHelpTranslatePage.routeName: (_) => const MaterialStyleHelpTranslatePage(),
  MaterialStyleLibrariesPage.routeName: (_) => const MaterialStyleLibrariesPage(),
  MaterialStyleNotificationsPrivacyPage.routeName: (_) => const MaterialStyleNotificationsPrivacyPage(),
  MaterialStyleRecentlyAddedPage.routeName: (_) => const MaterialStyleRecentlyAddedPage(),
  MaterialStyleSettingsPage.routeName: (_) => const MaterialStyleSettingsPage(),
  MaterialStyleStatisticsPage.routeName: (_) => const MaterialStyleStatisticsPage(),
  MaterialStyleUsersPage.routeName: (_) => const MaterialStyleUsersPage(),
  MaterialStyleWizardPage.routeName: (_) => const MaterialStyleWizardPage(),
};

Map<String, Widget Function(BuildContext)> cupertinoRoutes = {
  CupertinoStyleActivityPage.routeName: (_) => const CupertinoStyleActivityPage(),
  CupertinoStyleAnnouncementsPage.routeName: (_) => const CupertinoStyleAnnouncementsPage(),
  CupertinoStyleChangelogPage.routeName: (_) => const CupertinoStyleChangelogPage(),
  CupertinoStyleDonatePage.routeName: (_) => const CupertinoStyleDonatePage(),
  CupertinoStyleGraphsPage.routeName: (_) => const CupertinoStyleGraphsPage(),
  CupertinoStyleHelpTranslatePage.routeName: (_) => const CupertinoStyleHelpTranslatePage(),
  CupertinoStyleHistoryPage.routeName: (_) => const CupertinoStyleHistoryPage(),
  CupertinoStyleLibrariesPage.routeName: (_) => const CupertinoStyleLibrariesPage(),
  CupertinoStyleNotificationsPrivacyPage.routeName: (_) => const CupertinoStyleNotificationsPrivacyPage(),
  CupertinoStyleRecentlyAddedPage.routeName: (_) => const CupertinoStyleRecentlyAddedPage(),
  CupertinoStyleSettingsPage.routeName: (_) => const CupertinoStyleSettingsPage(),
  CupertinoStyleStatisticsPage.routeName: (_) => const CupertinoStyleStatisticsPage(),
  CupertinoStyleUsersPage.routeName: (_) => const CupertinoStyleUsersPage(),
  CupertinoStyleWizardPage.routeName: (_) => const CupertinoStyleWizardPage(),
};

class AppFramework extends StatelessWidget {
  const AppFramework({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      buildWhen: (previous, current) {
        if (previous is SettingsSuccess && current is SettingsSuccess) {
          final bool appStyleChange = previous.appSettings.appStyle != current.appSettings.appStyle;
          final bool fontChange =
              previous.appSettings.useAtkinsonHyperlegible != current.appSettings.useAtkinsonHyperlegible;
          final bool currentThemeIsDynamic = current.appSettings.theme == ThemeType.dynamic;
          final bool themeChange = previous.appSettings.theme != current.appSettings.theme;
          final bool themeSystemColorChange =
              previous.appSettings.themeUseSystemColor != current.appSettings.themeUseSystemColor;
          final bool themeCustomColorChange =
              previous.appSettings.themeCustomColor != current.appSettings.themeCustomColor;
          final bool themeEnhancementChange =
              previous.appSettings.themeEnhancement != current.appSettings.themeEnhancement;

          if (appStyleChange ||
              fontChange ||
              themeChange ||
              themeEnhancementChange ||
              (currentThemeIsDynamic && (themeSystemColorChange || themeCustomColorChange))) {
            return true;
          }
        }
        return false;
      },
      builder: (context, state) {
        final bool useAtkinsonHyperLegible;
        final ThemeType theme;
        final bool themeUseSystemColor;
        final Color themeCustomColor;
        final ThemeEnhancementType themeEnhancement;
        final AppStyle appStyle;

        if (state is SettingsSuccess) {
          useAtkinsonHyperLegible = state.appSettings.useAtkinsonHyperlegible;
          theme = state.appSettings.theme;
          themeUseSystemColor = state.appSettings.themeUseSystemColor;
          themeCustomColor = state.appSettings.themeCustomColor;
          themeEnhancement = state.appSettings.themeEnhancement;
          appStyle = state.appSettings.appStyle;
        } else {
          useAtkinsonHyperLegible = di.sl<Settings>().getUseAtkinsonHyperlegible();
          theme = di.sl<Settings>().getTheme();
          themeUseSystemColor = di.sl<Settings>().getThemeUseSystemColor();
          themeCustomColor = di.sl<Settings>().getThemeCustomColor();
          themeEnhancement = di.sl<Settings>().getThemeEnhancement();
          appStyle = di.sl<Settings>().getAppStyle();
        }

        final Color systemColor = SystemTheme.accentColor.accent;

        if (appStyle == AppStyle.cupertino) {
          currentAppStyle = AppStyle.cupertino;
          return _CupertinoFramework(
            useAtkinsonHyperLegible: useAtkinsonHyperLegible,
            theme: theme,
            themeUseSystemColor: themeUseSystemColor,
            themeCustomColor: themeCustomColor,
            systemColor: systemColor,
            themeEnhancement: themeEnhancement,
          );
        }

        // Read and clear the pending route. Once either platform consumes it,
        // subsequent style switches get null and won't re-navigate.
        final String? initialRoute = appInitialRoute.value;
        appInitialRoute.value = null;

        currentAppStyle = AppStyle.material;
        return _MaterialFramework(
          initialRoute: initialRoute,
          useAtkinsonHyperLegible: useAtkinsonHyperLegible,
          theme: theme,
          themeUseSystemColor: themeUseSystemColor,
          themeCustomColor: themeCustomColor,
          systemColor: systemColor,
          themeEnhancement: themeEnhancement,
        );
      },
    );
  }
}

class _MaterialFramework extends StatefulWidget {
  final String? initialRoute;
  final bool useAtkinsonHyperLegible;
  final ThemeType theme;
  final bool themeUseSystemColor;
  final Color themeCustomColor;
  final Color systemColor;
  final ThemeEnhancementType themeEnhancement;

  const _MaterialFramework({
    required this.initialRoute,
    required this.useAtkinsonHyperLegible,
    required this.theme,
    required this.themeUseSystemColor,
    required this.themeCustomColor,
    required this.systemColor,
    required this.themeEnhancement,
  });

  @override
  State<_MaterialFramework> createState() => _MaterialFrameworkState();

  static Widget home() {
    switch (di.sl<Settings>().getHomePage()) {
      case 'history':
        return const MaterialStyleHistoryPage();
      case 'recent':
        return const MaterialStyleRecentlyAddedPage();
      case 'libraries':
        return const MaterialStyleLibrariesPage();
      case 'users':
        return const MaterialStyleUsersPage();
      case 'statistics':
        return const MaterialStyleStatisticsPage();
      case 'graphs':
        return const MaterialStyleGraphsPage();
      default:
        return const MaterialStyleActivityPage();
    }
  }
}

class _MaterialFrameworkState extends State<_MaterialFramework> {
  bool _changelogPushed = false;

  @override
  Widget build(BuildContext context) {
    final bool pushChangelog = widget.initialRoute == MaterialStyleChangelogPage.routeName;

    return BlocListener<SettingsBloc, SettingsState>(
      // Push changelog on top of home so the back button is available.
      // Passing '/changelog' as MaterialApp's initialRoute with home:null makes
      // it the nav stack root with no way to dismiss it. Waits for
      // SettingsSuccess, at which point navigatorKey is valid.
      //
      // Tracked as pushed because that transition repeats: initialRoute is held
      // for the life of the widget, so any later SettingsLoad emits
      // SettingsInProgress and then SettingsSuccess again, and the changelog
      // would land on top of whichever page asked for the reload.
      listenWhen: (previous, current) =>
          pushChangelog && !_changelogPushed && previous is! SettingsSuccess && current is SettingsSuccess,
      listener: (context, state) async {
        _changelogPushed = true;
        await navigatorReady();
        if (!mounted) return;

        navigatorKey.currentState?.push(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (context) => const MaterialStyleChangelogPage(),
          ),
        );
      },
      child: MaterialApp(
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        localizationsDelegates: [...context.localizationDelegates, ...GlobalMaterialLocalizations.delegates],
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        title: 'Tautulli Remote',
        theme: ThemeHelper.materialThemeSelector(
          theme: widget.theme,
          color: (widget.themeUseSystemColor && defaultTargetPlatform.supportsAccentColor)
              ? widget.systemColor
              : widget.themeCustomColor,
          enhancement: widget.themeEnhancement,
          fontName: widget.useAtkinsonHyperLegible ? 'Atkinson Hyperlegible Next' : null,
        ),
        builder: (context, child) {
          return MaterialUiCompatibilityBridge(
            child: LocaleRebuilder(
              child: BlocBuilder<SettingsBloc, SettingsState>(
                builder: (context, state) {
                  if (state is SettingsSuccess) {
                    return _withMinimumTopPadding(context, DeviceLayoutScope(child: child!));
                  }

                  return const Scaffold(
                    body: MaterialStyleSettingsNotLoaded(),
                  );
                },
              ),
            ),
          );
        },
        routes: materialRoutes,
        // Without this, a push to a name the routes table does not hold throws
        // on a null check inside WidgetsApp once asserts are stripped, so what
        // is a red screen in debug is a crash in release.
        onUnknownRoute: (settings) {
          di.sl<Logging>().warning('Navigation :: Ignored an unknown route [${settings.name}]');
          return MaterialPageRoute(builder: (_) => _MaterialFramework.home());
        },
        initialRoute: pushChangelog ? null : widget.initialRoute,
        home: (widget.initialRoute == null || pushChangelog) ? _MaterialFramework.home() : null,
      ),
    );
  }
}

class _CupertinoFramework extends StatelessWidget {
  final bool useAtkinsonHyperLegible;
  final ThemeType theme;
  final bool themeUseSystemColor;
  final Color themeCustomColor;
  final Color systemColor;
  final ThemeEnhancementType themeEnhancement;

  const _CupertinoFramework({
    required this.useAtkinsonHyperLegible,
    required this.theme,
    required this.themeUseSystemColor,
    required this.themeCustomColor,
    required this.systemColor,
    required this.themeEnhancement,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: [...context.localizationDelegates, ...GlobalMaterialLocalizations.delegates],
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      title: 'Tautulli Remote',
      theme: ThemeHelper.cupertinoThemeSelector(
        theme: theme,
        color: (themeUseSystemColor && defaultTargetPlatform.supportsAccentColor) ? systemColor : themeCustomColor,
        enhancement: themeEnhancement,
        fontName: useAtkinsonHyperLegible ? 'Atkinson Hyperlegible Next' : null,
      ),
      builder: (context, child) {
        // CupertinoTheme does not support a fontName like MaterialTheme. As a result we need to edit the CupertinoTheme and use that to change the Cupertino widgets and the DefaultTextStyle below.
        CupertinoThemeData theme = CupertinoTheme.of(context);
        final fontFamily = GoogleFonts.getFont(
          useAtkinsonHyperLegible ? 'Atkinson Hyperlegible Next' : 'Open Sans',
        ).fontFamily;
        final cupertinoTheme = theme.copyWith(
          textTheme: theme.textTheme.copyWith(
            textStyle: theme.textTheme.textStyle.copyWith(fontFamily: fontFamily),
            navLargeTitleTextStyle: theme.textTheme.navLargeTitleTextStyle.copyWith(fontFamily: fontFamily),
            actionTextStyle: theme.textTheme.actionTextStyle.copyWith(fontFamily: fontFamily),
            dateTimePickerTextStyle: theme.textTheme.dateTimePickerTextStyle.copyWith(fontFamily: fontFamily),
            navActionTextStyle: theme.textTheme.navActionTextStyle.copyWith(fontFamily: fontFamily),
            navTitleTextStyle: theme.textTheme.navTitleTextStyle.copyWith(fontFamily: fontFamily),
            pickerTextStyle: theme.textTheme.pickerTextStyle.copyWith(fontFamily: fontFamily),
            tabLabelTextStyle: theme.textTheme.tabLabelTextStyle.copyWith(fontFamily: fontFamily),
          ),
        );

        return CupertinoTheme(
          data: cupertinoTheme,
          child: DefaultTextStyle(
            style: cupertinoTheme.textTheme.textStyle,
            child: CupertinoUiCompatibilityBridge(
              child: LocaleRebuilder(
                child: BlocBuilder<SettingsBloc, SettingsState>(
                  builder: (context, state) {
                    if (state is SettingsSuccess) {
                      return _withMinimumTopPadding(context, DeviceLayoutScope(child: child!));
                    }

                    return const Scaffold(
                      body: CupertinoStyleSettingsNotLoaded(),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
      routes: cupertinoRoutes,
      // Same null check as the Material framework guards; the Navigator is
      // shared, so an unmapped push crashes a release build either way.
      onUnknownRoute: (settings) {
        di.sl<Logging>().warning('Navigation :: Ignored an unknown route [${settings.name}]');
        return CupertinoPageRoute(builder: (_) => const CupertinoStyleTabScaffold());
      },
      home: const CupertinoStyleTabScaffold(),
    );
  }
}

// The iPhone Duo reports no top padding because its status bar sits in a column on the right.
Widget _withMinimumTopPadding(BuildContext context, Widget child) {
  if (defaultTargetPlatform != TargetPlatform.iOS) return child;

  final MediaQueryData mediaQuery = MediaQuery.of(context);
  return MediaQuery(
    data: mediaQuery.copyWith(
      padding: mediaQuery.padding.copyWith(top: math.max(mediaQuery.padding.top, 20)),
      viewPadding: mediaQuery.viewPadding.copyWith(top: math.max(mediaQuery.viewPadding.top, 20)),
    ),
    child: child,
  );
}
