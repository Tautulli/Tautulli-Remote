import 'package:auto_size_text/auto_size_text.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cupertino_style_fold_aware.dart';
import '../../../app_framework.dart';
import '../../../features/activity/presentation/pages/cupertino/cupertino_style_activity_page.dart';
import '../../../features/announcements/presentation/bloc/announcements_bloc.dart';
import '../../../features/changelog/presentation/pages/cupertino/cupertino_style_changelog_page.dart';
import '../../../features/history/presentation/pages/cupertino/cupertino_style_history_page.dart';
import '../../../features/libraries/presentation/pages/cupertino/cupertino_style_libraries_page.dart';
import '../../../features/more/presentation/pages/cupertino/cupertino_style_more_page.dart';
import '../../../features/recently_added/presentation/pages/cupertino/cupertino_style_recently_added_page.dart';
import '../../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../../features/wizard/presentation/pages/cupertino/cupertino_style_wizard_page.dart';
import '../../../translations/locale_keys.g.dart';
import '../../device_layout/device_layout.dart';
import '../../device_layout/vertical_bar_actions.dart';
import '../../global_keys/global_keys.dart';
import '../../rate_app/rate_app.dart';
import '../base/double_back_to_exit.dart';
import '../base/notifying_icon.dart';
import 'dialogs/cupertino_style_rate_app_dialog.dart';

const double _tabBarHeight = 55;
const double _iconTopPadding = 5;
const double _tabLabelFontSize = 10;
const double _tabLabelMinFontSize = 7;
const double _railMinWidth = 44;
const double _railFallbackWidth = 56;
const double _railItemSize = 44;
const double _railSpacing = 8;

/// Width of the vertical rail for a safe-area [inset] on its side: the inset itself, or a fallback when the inset is
/// too small to hold the icons.
double _railWidth(double inset) => inset < _railMinWidth ? _railFallbackWidth : inset;

class CupertinoStyleTabScaffold extends StatefulWidget {
  const CupertinoStyleTabScaffold({super.key});

  @override
  State<CupertinoStyleTabScaffold> createState() => _CupertinoStyleTabScaffoldState();
}

class _CupertinoStyleTabScaffoldState extends State<CupertinoStyleTabScaffold> {
  late final AutoSizeGroup _tabLabelGroup;
  late final VerticalBarActionsController _verticalBarActions;

  @override
  void initState() {
    super.initState();
    _verticalBarActions = VerticalBarActionsController();
    _tabLabelGroup = AutoSizeGroup();
    cupertinoTabController.index = 0;
    cupertinoTabController.addListener(_onTabChanged);

    // CupertinoStyleTabScaffold is only inserted into the tree after SettingsSuccess
    // (gated by CupertinoApp.builder's BlocBuilder), so settings are guaranteed loaded
    // here — no need to wait for a BlocListener transition.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final route = appInitialRoute.value;
      appInitialRoute.value = null;

      if (route == CupertinoStyleWizardPage.routeName) {
        await showCupertinoStyleSheet(
          context: context,
          enableDrag: false,
          scrollableBuilder: (context, scrollController) => const CupertinoStyleWizardPage(),
        );
      } else if (route == CupertinoStyleChangelogPage.routeName) {
        await navigatorKey.currentState?.push(
          CupertinoPageRoute(
            fullscreenDialog: true,
            builder: (context) => const CupertinoStyleChangelogPage(),
          ),
        );
      }

      if (!mounted) return;

      if (!await initRateApp()) return;
      if (!mounted) return;
      if (rateApp.shouldOpenDialog) {
        showCupertinoDialog(
          context: context,
          builder: (context) => const CupertinoStyleRateAppDialog(),
        );
      }
    });
  }

  @override
  void dispose() {
    cupertinoTabController.removeListener(_onTabChanged);
    _verticalBarActions.dispose();
    super.dispose();
  }

  void _onTabChanged() => setState(() {});

  Widget _buildTabLabel(BuildContext context, String text, int tabIndex) {
    return AutoSizeText(
      text,
      group: _tabLabelGroup,
      style: TextStyle(
        fontSize: _tabLabelFontSize,
        color: cupertinoTabController.index == tabIndex
            ? CupertinoTheme.of(context).primaryColor
            : CupertinoColors.inactiveGray,
      ),
      minFontSize: _tabLabelMinFontSize,
      maxLines: 1,
    );
  }

  BottomNavigationBarItem _buildTabItem(
    BuildContext context, {
    required Widget icon,
    required String label,
    required int tabIndex,
    required bool vertical,
  }) {
    // The rail needs the label for semantics only; set in horizontal mode CupertinoTabBar would draw its own text.
    if (vertical) {
      return BottomNavigationBarItem(icon: icon, label: label);
    }

    return BottomNavigationBarItem(
      icon: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: _iconTopPadding),
            child: icon,
          ),
          _buildTabLabel(context, label, tabIndex),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final layout = DeviceLayout.of(context);
    final bool vertical = layout.hasVerticalBar;

    // Pages are inset by the rail's actual width, which is wider than the safe-area inset when that is small.
    final EdgeInsets safePadding = MediaQuery.paddingOf(context);
    final double? railInset = switch (layout.verticalBar) {
      VerticalBarSide.left => _railWidth(safePadding.left),
      VerticalBarSide.right => _railWidth(safePadding.right),
      null => null,
    };

    Widget insetForRail(BuildContext context, Widget page) {
      // Always inserted, so the tree keeps its shape when the rail appears or disappears.
      final data = MediaQuery.of(context);
      final bool onLeft = layout.verticalBar == VerticalBarSide.left;

      return MediaQuery(
        data: railInset == null
            ? data
            : data.copyWith(
                padding: onLeft ? data.padding.copyWith(left: railInset) : data.padding.copyWith(right: railInset),
                viewPadding: onLeft
                    ? data.viewPadding.copyWith(left: railInset)
                    : data.viewPadding.copyWith(right: railInset),
              ),
        child: page,
      );
    }

    return VerticalBarActionsScope(
      controller: _verticalBarActions,
      child: CupertinoTabScaffold(
        controller: cupertinoTabController,
        tabBar: _SideInsetTabBar(
          // Just short of opaque, so pages still lay out behind the bar and show beside it in side insets.
          backgroundColor: const Color(0xFC1D1D1D),
          height: _tabBarHeight,
          iconSize: 20,
          verticalBar: vertical ? layout.verticalBar : null,
          items: [
            _buildTabItem(
              context,
              icon: const Icon(CupertinoIcons.tv, size: 24),
              label: LocaleKeys.activity_title.tr(),
              tabIndex: 0,
              vertical: vertical,
            ),
            _buildTabItem(
              context,
              icon: const Icon(CupertinoIcons.gobackward, size: 24),
              label: LocaleKeys.history_title.tr(),
              tabIndex: 1,
              vertical: vertical,
            ),
            _buildTabItem(
              context,
              icon: const Icon(CupertinoIcons.clock, size: 24),
              label: LocaleKeys.recently_added_title.tr(),
              tabIndex: 2,
              vertical: vertical,
            ),
            _buildTabItem(
              context,
              icon: const Icon(CupertinoIcons.film, size: 24),
              label: LocaleKeys.libraries_title.tr(),
              tabIndex: 3,
              vertical: vertical,
            ),
            _buildTabItem(
              context,
              icon: const _MoreTabIcon(),
              label: LocaleKeys.more_title.tr(),
              tabIndex: 4,
              vertical: vertical,
            ),
          ],
        ),
        tabBuilder: (context, index) {
          if (index == 4) {
            return CupertinoTabView(
              routes: cupertinoRoutes,
              navigatorKey: moreTabNavigatorKey,
              builder: (context) => insetForRail(
                context,
                const DoubleBackToExit(
                  child: CupertinoStyleMorePage(),
                ),
              ),
            );
          }

          return CupertinoTabView(
            routes: cupertinoRoutes,
            builder: (context) => insetForRail(context, _buildTab(context, index)),
          );
        },
      ),
    );
  }

  Widget _buildTab(BuildContext context, int index) {
    // Tabs stay alive, so the key is what makes the pages below load again when the setting changes.
    final archivedDataKey = ValueKey(
      context.select<SettingsBloc, bool>((bloc) {
        final state = bloc.state;
        return state is SettingsSuccess && state.appSettings.showArchivedData;
      }),
    );

    switch (index) {
      case 1:
        return DoubleBackToExit(
          child: CupertinoStyleHistoryPage(key: archivedDataKey, showBackButton: false),
        );
      case 2:
        return const DoubleBackToExit(
          child: CupertinoStyleRecentlyAddedPage(showBackButton: false),
        );
      case 3:
        return DoubleBackToExit(
          child: CupertinoStyleLibrariesPage(key: archivedDataKey, showBackButton: false),
        );
      case 0:
      default:
        return const DoubleBackToExit(
          child: CupertinoStyleActivityPage(showBackButton: false),
        );
    }
  }
}

//* Allows the icon for the more tab to only be rebuilt when the icon needs to be turned on (navigating away from more tab) or off (navigating to more tab)
class _MoreTabIcon extends StatefulWidget {
  const _MoreTabIcon();

  @override
  State<_MoreTabIcon> createState() => _MoreTabIconState();
}

class _MoreTabIconState extends State<_MoreTabIcon> {
  int _previousIndex = 0;

  @override
  void initState() {
    super.initState();
    _previousIndex = cupertinoTabController.index;
    cupertinoTabController.addListener(_onTabChanged);
  }

  @override
  void dispose() {
    cupertinoTabController.removeListener(_onTabChanged);
    super.dispose();
  }

  void _onTabChanged() {
    final currentIndex = cupertinoTabController.index;
    if (_previousIndex == 4 || currentIndex == 4) {
      setState(() {});
    }
    _previousIndex = currentIndex;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AnnouncementsBloc, AnnouncementsState>(
      builder: (context, state) {
        return ((state is AnnouncementsSuccess && state.unread) && cupertinoTabController.index != 4)
            ? NotifyingIcon(
                icon: CupertinoIcons.ellipsis,
                baseColor: CupertinoColors.inactiveGray,
                notifyingColor: CupertinoTheme.of(context).primaryColor,
                size: 24,
              )
            : const Icon(
                CupertinoIcons.ellipsis,
                size: 24,
              );
      },
    );
  }
}

class _SideInsetTabBar extends CupertinoTabBar {
  const _SideInsetTabBar({
    super.key,
    required super.items,
    super.onTap,
    super.currentIndex,
    super.backgroundColor,
    super.activeColor,
    super.inactiveColor,
    super.iconSize,
    super.height,
    super.border,
    this.verticalBar,
  });

  /// Side of the vertical rail when the bar is rendered as one, otherwise null.
  final VerticalBarSide? verticalBar;

  @override
  Size get preferredSize => verticalBar != null ? Size.zero : super.preferredSize;

  @override
  Widget build(BuildContext context) {
    final EdgeInsets padding = MediaQuery.paddingOf(context);
    if (verticalBar != null) {
      return _buildRail(context, padding);
    }

    if (padding.left == 0 && padding.right == 0) {
      return super.build(context);
    }

    return Padding(
      padding: EdgeInsets.only(left: padding.left, right: padding.right),
      child: ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: padding.left > 0 ? const Radius.circular(12) : Radius.zero,
          topRight: padding.right > 0 ? const Radius.circular(12) : Radius.zero,
        ),
        child: super.build(context),
      ),
    );
  }

  // A Stack does not absorb hits in empty space (RenderBox.hitTest only adds itself when a child is hit or
  // hitTestSelf is true), so page content beside the rail stays tappable.
  Widget _buildRail(BuildContext context, EdgeInsets padding) {
    final bool onLeft = verticalBar == VerticalBarSide.left;

    final double width = _railWidth(onLeft ? padding.left : padding.right);

    final Color background = CupertinoDynamicColor.resolve(
      backgroundColor ?? CupertinoTheme.of(context).barBackgroundColor,
      context,
    );
    final BorderSide separator = BorderSide(
      color: CupertinoDynamicColor.resolve(CupertinoColors.separator, context),
      width: 0.5,
    );
    final Color activeTint = activeColor ?? CupertinoTheme.of(context).primaryColor;
    final Color inactiveTint = inactiveColor;

    final Widget tabs = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < items.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == items.length - 1 ? 0 : _railSpacing),
            child: Semantics(
              button: true,
              selected: i == currentIndex,
              label: items[i].label,
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap?.call(i),
                child: SizedBox(
                  width: width,
                  height: _railItemSize,
                  child: Center(
                    child: IconTheme(
                      data: IconThemeData(
                        color: i == currentIndex ? activeTint : inactiveTint,
                        size: 24,
                      ),
                      child: i == currentIndex ? items[i].activeIcon : items[i].icon,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    final VoidCallback? onBack = VerticalBarActionsScope.watch(context)?.onBack;

    final Widget railContent;
    if (onBack == null) {
      railContent = Align(alignment: Alignment.bottomCenter, child: tabs);
    } else {
      railContent = IntrinsicHeight(
        child: Column(
          children: [
            Semantics(
              button: true,
              label: CupertinoLocalizations.of(context).backButtonLabel,
              excludeSemantics: true,
              child: CupertinoButton(
                padding: EdgeInsets.zero,
                minimumSize: const Size(_railItemSize, _railItemSize),
                onPressed: onBack,
                child: Icon(CupertinoIcons.back, size: 26, color: activeTint),
              ),
            ),
            const Spacer(),
            tabs,
          ],
        ),
      );
    }

    return SizedBox.expand(
      child: Stack(
        children: [
          Positioned(
            top: 0,
            bottom: 0,
            left: onLeft ? 0 : null,
            right: onLeft ? null : 0,
            width: width,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: background,
                border: Border(
                  right: onLeft ? separator : BorderSide.none,
                  left: onLeft ? BorderSide.none : separator,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.only(top: kVerticalBarStatusReserve, bottom: padding.bottom),
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    reverse: true,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: constraints.maxHeight),
                      child: railContent,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  CupertinoTabBar copyWith({
    Key? key,
    List<BottomNavigationBarItem>? items,
    Color? backgroundColor,
    Color? activeColor,
    Color? inactiveColor,
    double? iconSize,
    double? height,
    Border? border,
    int? currentIndex,
    ValueChanged<int>? onTap,
  }) {
    return _SideInsetTabBar(
      key: key ?? this.key,
      items: items ?? this.items,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      activeColor: activeColor ?? this.activeColor,
      inactiveColor: inactiveColor ?? this.inactiveColor,
      iconSize: iconSize ?? this.iconSize,
      height: height ?? this.height,
      border: border ?? this.border,
      currentIndex: currentIndex ?? this.currentIndex,
      onTap: onTap ?? this.onTap,
      verticalBar: verticalBar,
    );
  }
}
