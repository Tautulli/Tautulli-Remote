import 'package:badges/badges.dart' as badges;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_inner_drawer/inner_drawer.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../dependency_injection.dart' as di;
import '../../../features/announcements/presentation/bloc/announcements_bloc.dart';
import '../../../features/settings/domain/usecases/settings.dart';
import '../../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../../translations/locale_keys.g.dart';
import '../../database/data/models/server_model.dart';
import '../../device_layout/device_layout.dart';
import '../../helpers/theme_helper.dart';
import '../base/double_back_to_exit.dart';
import '../base/tautulli_logo_title.dart';

class MaterialStyleScaffoldWithInnerDrawer extends StatefulWidget {
  final Widget title;
  final Widget body;
  final List<Widget>? actions;

  const MaterialStyleScaffoldWithInnerDrawer({
    super.key,
    required this.title,
    required this.body,
    this.actions,
  });

  @override
  State<MaterialStyleScaffoldWithInnerDrawer> createState() => _MaterialStyleScaffoldWithInnerDrawerState();
}

class _MaterialStyleScaffoldWithInnerDrawerState extends State<MaterialStyleScaffoldWithInnerDrawer> {
  final GlobalKey<InnerDrawerState> innerDrawerKey = GlobalKey<InnerDrawerState>();

  @override
  Widget build(BuildContext context) {
    double calculateDrawerOffset() {
      // Tested Virtual Devices Sizes
      // Pixel C portrait: 900 x 1224
      // Pixel 4 portrait: 392.72727272727275 x 781.0909090909091
      // Pixel 6 portrait: 360 x 752
      // 7.6" Foldable (closed) portrait: 294.6666666666667 x 688
      // 7.6" Foldable (open) portrait: 589.3333333333334 x 688
      // Galaxy Tab S8 portrait: 1066.6666666666667 x 1650.6666666666667
      // S22 Ultra 5G portrait: 480 x 981.3333333333334
      // OnePlus 7T portrait: 360 x 752

      final double width = MediaQuery.of(context).size.width;

      if (width >= 1600) return -0.65; // Tuned on Galaxy Tab S8
      if (width >= 1200) return -0.55; // Tuned on Pixel C
      if (width >= 1000) return -0.4; // Tuned on Galaxy Tab S8
      if (width >= 900) return -0.35; // Tuned on Pixel C
      if (width >= 700) return -0.3; // Tuned on Pixel 4
      if (width >= 600) return -0.25; // Tuned on 7.6" Foldable Open
      if (width >= 500) return -0.15; // Tuned on 7.6" Foldable Open
      if (width >= 400) return 0.25; // Tuned on S22 Ultra 5G
      if (width >= 300) return 0.6; // Tuned on Pixel 6
      if (width >= 200) return 0.7; // Tuned on 7.6" Foldable Closed
      return 0.4;
    }

    final placement = DeviceLayout.navigationPlacement(context);
    final verticalBar = DeviceLayout.of(context).verticalBar;

    Widget pageBody = SafeArea(
      bottom: false,
      child: DoubleBackToExit(
        innerDrawerKey: innerDrawerKey,
        child: widget.body,
      ),
    );

    if (placement == NavigationPlacement.rail) {
      pageBody = Row(
        children: [
          const SafeArea(right: false, child: _AppRail()),
          const VerticalDivider(width: 1),
          Expanded(
            child: MediaQuery.removePadding(context: context, removeLeft: true, child: pageBody),
          ),
        ],
      );
    }

    Widget scaffold = Scaffold(
      appBar: _buildAppBar(context),
      body: pageBody,
    );

    if (placement == NavigationPlacement.verticalBar && verticalBar != null) {
      final data = MediaQuery.of(context);
      final padding = data.padding;
      final inset = verticalBar == VerticalBarSide.left ? padding.left : padding.right;
      final stripWidth = inset < 44 ? 72.0 : inset;
      final onLeft = verticalBar == VerticalBarSide.left;

      // The scaffold is inset by the rail's actual width, which is wider than the safe-area inset when that is small.
      scaffold = MediaQuery(
        data: data.copyWith(
          padding: onLeft ? padding.copyWith(left: stripWidth) : padding.copyWith(right: stripWidth),
          viewPadding: onLeft
              ? data.viewPadding.copyWith(left: stripWidth)
              : data.viewPadding.copyWith(right: stripWidth),
        ),
        child: scaffold,
      );

      // StackFit.expand keeps the scaffold full size. The Positioned rail only hit-tests inside its own strip, so
      // taps anywhere else reach the scaffold underneath.
      scaffold = Stack(
        fit: StackFit.expand,
        children: [
          scaffold,
          Positioned(
            top: 0,
            bottom: 0,
            left: verticalBar == VerticalBarSide.left ? 0 : null,
            right: verticalBar == VerticalBarSide.right ? 0 : null,
            width: stripWidth,
            child: ColoredBox(
              color: Theme.of(context).colorScheme.surface,
              child: Padding(
                padding: EdgeInsets.only(top: kVerticalBarStatusReserve, bottom: padding.bottom),
                child: MediaQuery.removePadding(
                  context: context,
                  removeLeft: true,
                  removeRight: true,
                  removeTop: true,
                  removeBottom: true,
                  child: _AppRail(width: stripWidth, bottomAligned: true),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        systemNavigationBarColor: Theme.of(context).colorScheme.surface,
      ),
      child: InnerDrawer(
        key: innerDrawerKey,
        onTapClose: true,
        swipeChild: true,
        offset: IDOffset.horizontal(calculateDrawerOffset()),
        backgroundDecoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              ThemeHelper.darkenedColor(
                Theme.of(context).colorScheme.surface,
              ),
              Theme.of(context).colorScheme.surface,
            ],
          ),
        ),
        leftChild: _AppDrawer(innerDrawerKey: innerDrawerKey),
        scaffold: scaffold,
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      forceMaterialTransparency: true,
      centerTitle: defaultTargetPlatform == TargetPlatform.iOS,
      leading: BlocBuilder<AnnouncementsBloc, AnnouncementsState>(
        builder: (context, announcementsState) {
          return BlocBuilder<SettingsBloc, SettingsState>(
            builder: (context, settingsState) {
              settingsState as SettingsSuccess;

              return IconButton(
                icon: badges.Badge(
                  badgeAnimation: const badges.BadgeAnimation.fade(
                    animationDuration: Duration(milliseconds: 400),
                  ),
                  badgeStyle: badges.BadgeStyle(
                    badgeColor: Theme.of(context).colorScheme.primary,
                    borderSide: BorderSide(
                      width: 2,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                  ),
                  position: badges.BadgePosition.topEnd(top: 1, end: -2),
                  showBadge:
                      (announcementsState is AnnouncementsSuccess && announcementsState.unread) ||
                      settingsState.appSettings.appUpdateAvailable,
                  child: const Icon(Icons.menu),
                ),
                onPressed: () {
                  innerDrawerKey.currentState?.open();
                },
              );
            },
          );
        },
      ),
      title: widget.title,
      actions: widget.actions,
    );
  }
}

class _Destination {
  final String route;
  final FaIconData icon;
  final String label;
  final double? iconSize;
  final Color? iconColor;

  const _Destination(this.route, this.icon, this.label, {this.iconSize, this.iconColor});

  Widget buildIcon(BuildContext context) => FaIcon(
    icon,
    size: iconSize,
    color: iconColor ?? Theme.of(context).colorScheme.onSurface,
  );
}

const List<_Destination> _destinations = [
  _Destination('/activity', FontAwesomeIcons.tv, LocaleKeys.activity_title, iconSize: 20),
  _Destination('/history', FontAwesomeIcons.clockRotateLeft, LocaleKeys.history_title),
  _Destination('/recent', FontAwesomeIcons.clock, LocaleKeys.recently_added_title),
  _Destination('/libraries', FontAwesomeIcons.photoFilm, LocaleKeys.libraries_title, iconSize: 20),
  _Destination('/users', FontAwesomeIcons.users, LocaleKeys.users_title, iconSize: 20),
  _Destination('/statistics', FontAwesomeIcons.listOl, LocaleKeys.statistics_title),
  _Destination('/graphs', FontAwesomeIcons.chartColumn, LocaleKeys.graphs_title),
  _Destination('/announcements', FontAwesomeIcons.bullhorn, LocaleKeys.announcements_title),
  _Destination('/donate', FontAwesomeIcons.solidHeart, LocaleKeys.donate_title, iconColor: Colors.red),
  _Destination('/settings', FontAwesomeIcons.gears, LocaleKeys.settings_title, iconSize: 21),
];

/// Index of the destination for the current route, or -1 when the route has no destination.
int _currentDestinationIndex(BuildContext context) {
  final routeName = ModalRoute.of(context)?.settings.name;
  final effectiveRoute = routeName == '/' ? '/${di.sl<Settings>().getHomePage()}' : routeName ?? '';
  final index = _destinations.indexWhere((destination) => destination.route == effectiveRoute);
  return index;
}

class _AppRail extends StatelessWidget {
  final double? width;

  /// Anchor the destinations to the bottom (vertical bar strip) instead of centering them.
  final bool bottomAligned;

  const _AppRail({this.width, this.bottomAligned = false});

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _currentDestinationIndex(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          reverse: bottomAligned,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: NavigationRail(
                minWidth: width,
                groupAlignment: bottomAligned ? 1.0 : 0.0,
                labelType: NavigationRailLabelType.none,
                backgroundColor: Theme.of(context).colorScheme.surface,
                selectedIndex: selectedIndex < 0 ? null : selectedIndex,
                onDestinationSelected: (index) {
                  if (index != selectedIndex) {
                    Navigator.of(context).pushReplacementNamed(_destinations[index].route);
                  }
                },
                destinations: [
                  for (final destination in _destinations)
                    NavigationRailDestination(
                      icon: destination.buildIcon(context),
                      label: Text(destination.label.tr()),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AppDrawer extends StatefulWidget {
  final GlobalKey<InnerDrawerState> innerDrawerKey;

  const _AppDrawer({
    required this.innerDrawerKey,
  });

  @override
  State<_AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<_AppDrawer> {
  int screenIndex = -1;

  @override
  void initState() {
    super.initState();

    SchedulerBinding.instance.addPostFrameCallback((_) {
      setState(() {
        screenIndex = _currentDestinationIndex(context);
      });
    });
  }

  void handleScreenChanged(int selectedScreen) {
    if (selectedScreen != screenIndex) {
      Navigator.of(context).pushReplacementNamed(_destinations[selectedScreen].route);
    } else {
      widget.innerDrawerKey.currentState!.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final double height = MediaQuery.of(context).size.height;

    return MediaQuery.removePadding(
      context: context,
      removeTop: true,
      removeRight: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: MediaQuery.of(context).viewPadding.top,
            color: ThemeHelper.darkenedColor(
              Theme.of(context).colorScheme.surface,
            ),
          ),
          if (height > 500) const _Logo(),
          const _ServerSelector(),
          Expanded(
            child: DrawerTheme(
              data: const DrawerThemeData(shape: RoundedRectangleBorder()),
              child: NavigationDrawer(
                indicatorColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                elevation: 0,
                onDestinationSelected: handleScreenChanged,
                selectedIndex: screenIndex,
                children: [
                  const Gap(4),
                  for (final (index, destination) in _destinations.indexed) ...[
                    if (index == 7)
                      const Divider(
                        indent: 8,
                        endIndent: 8,
                      ),
                    NavigationDrawerDestination(
                      icon: SizedBox(width: 25, child: destination.buildIcon(context)),
                      label: _drawerLabel(destination),
                    ),
                  ],
                  const Gap(4),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _drawerLabel(_Destination destination) {
  switch (destination.route) {
    case '/announcements':
      return BlocBuilder<AnnouncementsBloc, AnnouncementsState>(
        builder: (context, state) => _DrawerLabel(
          destination.label,
          showDot: state is AnnouncementsSuccess && state.unread,
        ),
      );
    case '/settings':
      return BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) => _DrawerLabel(
          destination.label,
          showDot: state is SettingsSuccess && state.appSettings.appUpdateAvailable,
        ),
      );
    default:
      return _DrawerLabel(destination.label);
  }
}

class _DrawerLabel extends StatelessWidget {
  final String text;
  final bool showDot;

  const _DrawerLabel(this.text, {this.showDot = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Expanded(
            child: Text(
              text.tr(),
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
          ),
          if (showDot)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: FaIcon(
                FontAwesomeIcons.solidCircle,
                size: 12,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
        ],
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ThemeHelper.darkenedColor(
          Theme.of(context).colorScheme.surface,
        ),
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Gap(8),
          FittedBox(
            child: Padding(
              padding: EdgeInsets.only(
                left: 8,
                right: 16,
              ),
              child: TautulliLogoTitle(),
            ),
          ),
          Gap(16),
        ],
      ),
    );
  }
}

class _ServerSelector extends StatefulWidget {
  const _ServerSelector();

  @override
  State<_ServerSelector> createState() => _ServerSelectorState();
}

class _ServerSelectorState extends State<_ServerSelector> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  bool isOpen = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        if (state is SettingsSuccess && state.serverList.length > 1) {
          List<ServerModel> nonActiveServers = [...state.serverList];
          nonActiveServers.removeWhere(
            (server) => server.tautulliId == state.appSettings.activeServer.tautulliId,
          );

          return Material(
            color: ThemeHelper.darkenedColor(Theme.of(context).colorScheme.surface),
            elevation: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: SvgPicture.asset(
                    'assets/logos/logo_flat.svg',
                    colorFilter: ColorFilter.mode(
                      Theme.of(context).colorScheme.onSurface,
                      BlendMode.srcIn,
                    ),
                    height: 30,
                  ),
                  title: Text(
                    state.appSettings.activeServer.plexName,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  trailing: AnimatedRotation(
                    turns: isOpen ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.expand_more,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  onTap: () {
                    setState(() => isOpen = !isOpen);
                    if (isOpen) {
                      _controller.forward();
                    } else {
                      _controller.reverse();
                    }
                  },
                ),
                SizeTransition(
                  sizeFactor: _animation,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: nonActiveServers
                        .map(
                          (server) => ListTile(
                            leading: const SizedBox(width: 30),
                            title: Text(
                              server.plexName,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () {
                              setState(() => isOpen = false);
                              _controller.reverse();
                              context.read<SettingsBloc>().add(
                                SettingsUpdateActiveServer(activeServer: server),
                              );
                            },
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}
