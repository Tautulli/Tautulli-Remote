import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/global_keys/global_keys.dart';
import '../../../../../core/helpers/theme_helper.dart';
import '../../../../../core/widgets/base/list_detail_layout.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_detail_placeholder.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_list_section.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_notched_cupertino_list_tile.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_page_scaffold.dart';
import '../../../../../translations/locale_keys.g.dart';
import '../../../../announcements/presentation/bloc/announcements_bloc.dart';
import '../../../../announcements/presentation/pages/cupertino/cupertino_style_announcements_page.dart';
import '../../../../donate/presentation/pages/cupertino/cupertino_style_donate_page.dart';
import '../../../../graphs/presentation/pages/cupertino/cupertino_style_graphs_page.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../../settings/presentation/pages/cupertino/cupertino_style_settings_page.dart';
import '../../../../statistics/presentation/pages/cupertino/cupertino_style_statistics_page.dart';
import '../../../../users/presentation/pages/cupertino/cupertino_style_users_page.dart';

class CupertinoStyleMorePage extends StatelessWidget {
  const CupertinoStyleMorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoStyleMoreView();
  }
}

class CupertinoStyleMoreView extends StatefulWidget {
  const CupertinoStyleMoreView({super.key});

  @override
  State<CupertinoStyleMoreView> createState() => _CupertinoStyleMoreViewState();
}

class _CupertinoStyleMoreViewState extends State<CupertinoStyleMoreView> {
  static const _settingsKey = ('more', 'settings');

  /// Context inside the list pane's [ListDetailLayout], used to open Settings from a navigation request.
  BuildContext? _listContext;

  /// Whether a full-screen Settings route (not the detail pane) is open.
  bool _settingsPushed = false;

  @override
  void initState() {
    super.initState();

    moreNavigationPage.addListener(_handleMoreNavigation);

    if (moreNavigationPage.value != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleMoreNavigation();
      });
    }
  }

  @override
  void dispose() {
    moreNavigationPage.removeListener(_handleMoreNavigation);
    super.dispose();
  }

  void _handleMoreNavigation() {
    if (moreNavigationPage.value == null) return;
    if (!mounted) return;

    final page = moreNavigationPage.value;
    moreNavigationPage.value = null;

    switch (page) {
      case 'settings':
        final listContext = _listContext;
        if (_settingsPushed || listContext == null || !listContext.mounted) return;
        if (ListDetailLayout.isSelected(listContext, _settingsKey)) return;
        _openSettings(listContext);
    }
  }

  /// Opens Settings in the detail pane when the layout is split, otherwise pushes it full screen.
  void _openSettings(BuildContext listContext) {
    // `openDetail` returns immediately when it fills the pane, so only a pushed route is tracked.
    final pushed = !useListDetail(context);
    if (pushed) _settingsPushed = true;

    final result = openDetail(
      listContext,
      selectionKey: _settingsKey,
      builder: (context) => CupertinoStyleSettingsPage(
        showBackButton: true,
        previousPageTitle: LocaleKeys.more_title.tr(),
      ),
      fallbackRoute: (builder) => CupertinoPageRoute(builder: builder),
    );

    if (pushed) result.then((_) => _settingsPushed = false);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        state as SettingsSuccess;

        return ListDetailLayout(
          dividerColor: CupertinoColors.separator.resolveFrom(context),
          routeBuilder: (builder) => CupertinoPageRoute(builder: builder),
          placeholderBuilder: (context) => const CupertinoStyleDetailPlaceholder(icon: CupertinoIcons.ellipsis),
          list: Builder(
            builder: (context) {
              _listContext = context;

              return CupertinoStylePageScaffold(
                showBackButton: false,
                middle: const Text(LocaleKeys.more_title).tr(),
                child: Column(
                  children: [
                    CupertinoStyleListSection(
                      children: [
                        CupertinoStyleNotchedCupertinoListTile(
                          leading: const Icon(
                            CupertinoIcons.person_2_fill,
                            color: ThemeHelper.cupertinoListTileIconColor,
                          ),
                          trailing: const CupertinoListTileChevron(),
                          titleText: LocaleKeys.users_title.tr(),
                          onTap: () => Navigator.of(context).push(
                            CupertinoPageRoute(
                              builder: (context) => CupertinoStyleUsersPage(
                                showBackButton: true,
                                previousPageTitle: LocaleKeys.more_title.tr(),
                              ),
                            ),
                          ),
                        ),
                        CupertinoStyleNotchedCupertinoListTile(
                          leading: const Icon(
                            CupertinoIcons.list_number,
                            color: ThemeHelper.cupertinoListTileIconColor,
                          ),
                          trailing: const CupertinoListTileChevron(),
                          titleText: LocaleKeys.statistics_title.tr(),
                          onTap: () => Navigator.of(context).push(
                            CupertinoPageRoute(
                              builder: (context) => CupertinoStyleStatisticsPage(
                                showBackButton: true,
                                previousPageTitle: LocaleKeys.more_title.tr(),
                              ),
                            ),
                          ),
                        ),
                        CupertinoStyleNotchedCupertinoListTile(
                          leading: const Icon(
                            CupertinoIcons.chart_bar_alt_fill,
                            color: ThemeHelper.cupertinoListTileIconColor,
                          ),
                          trailing: const CupertinoListTileChevron(),
                          titleText: LocaleKeys.graphs_title.tr(),
                          selected: ListDetailLayout.isSelected(context, const ('more', 'graphs')),
                          onTap: () => openDetail(
                            context,
                            selectionKey: const ('more', 'graphs'),
                            builder: (context) => CupertinoStyleGraphsPage(
                              showBackButton: true,
                              previousPageTitle: LocaleKeys.more_title.tr(),
                            ),
                            fallbackRoute: (builder) => CupertinoPageRoute(builder: builder),
                          ),
                        ),
                      ],
                    ),
                    CupertinoStyleListSection(
                      children: [
                        CupertinoStyleNotchedCupertinoListTile(
                          leading: const Icon(
                            CupertinoIcons.bell_fill,
                            color: ThemeHelper.cupertinoListTileIconColor,
                          ),
                          trailing: BlocBuilder<AnnouncementsBloc, AnnouncementsState>(
                            builder: (context, state) {
                              return Row(
                                children: [
                                  if (state is AnnouncementsSuccess && state.unread)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8),
                                      child: Icon(
                                        CupertinoIcons.circle_fill,
                                        size: 12,
                                        color: CupertinoTheme.of(context).primaryColor,
                                      ),
                                    ),
                                  const CupertinoListTileChevron(),
                                ],
                              );
                            },
                          ),
                          titleText: LocaleKeys.announcements_title.tr(),
                          selected: ListDetailLayout.isSelected(context, const ('more', 'announcements')),
                          onTap: () => openDetail(
                            context,
                            selectionKey: const ('more', 'announcements'),
                            builder: (context) => CupertinoStyleAnnouncementsPage(
                              showBackButton: true,
                              previousPageTitle: LocaleKeys.more_title.tr(),
                            ),
                            fallbackRoute: (builder) => CupertinoPageRoute(builder: builder),
                          ),
                        ),
                        CupertinoStyleNotchedCupertinoListTile(
                          leading: const Icon(
                            CupertinoIcons.heart_fill,
                            color: CupertinoColors.systemRed,
                          ),
                          trailing: const CupertinoListTileChevron(),
                          titleText: LocaleKeys.donate_title.tr(),
                          selected: ListDetailLayout.isSelected(context, const ('more', 'donate')),
                          onTap: () => openDetail(
                            context,
                            selectionKey: const ('more', 'donate'),
                            builder: (context) => CupertinoStyleDonatePage(
                              showBackButton: true,
                              previousPageTitle: LocaleKeys.more_title.tr(),
                            ),
                            fallbackRoute: (builder) => CupertinoPageRoute(builder: builder),
                          ),
                        ),
                        CupertinoStyleNotchedCupertinoListTile(
                          leading: const Icon(
                            CupertinoIcons.gear_alt_fill,
                            color: ThemeHelper.cupertinoListTileIconColor,
                          ),
                          trailing: const CupertinoListTileChevron(),
                          titleText: LocaleKeys.settings_title.tr(),
                          selected: ListDetailLayout.isSelected(context, _settingsKey),
                          onTap: () => _openSettings(context),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
