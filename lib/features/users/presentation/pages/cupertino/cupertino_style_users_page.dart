import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../../../../../core/widgets/cupertino/cupertino_style_fold_aware.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_detail_placeholder.dart';
import '../../../../../core/widgets/base/list_detail_layout.dart';
import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/helpers/theme_helper.dart';
import '../../../../../core/pages/cupertino/cupertino_style_status_page.dart';
import '../../../../../core/types/bloc_status.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_bottom_loader.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_page_scaffold.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_refresh_page.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_sliver_fill_remaining.dart';
import '../../../../../dependency_injection.dart' as di;
import '../../../../../translations/locale_keys.g.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../bloc/users_table_bloc.dart';
import '../../widgets/base/user_details.dart';
import '../../widgets/cupertino/bottom_sheets/cupertino_style_users_filter_bottom_sheet.dart';
import '../../widgets/cupertino/cupertino_style_user_card.dart';

class CupertinoStyleUsersPage extends StatelessWidget {
  final bool showBackButton;
  final String? previousPageTitle;

  const CupertinoStyleUsersPage({
    super.key,
    this.showBackButton = true,
    this.previousPageTitle,
  });

  static const routeName = '/users';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di.sl<UsersTableBloc>(param1: context.read<SettingsBloc>()),
      child: CupertinoStyleUsersView(
        showBackButton: showBackButton,
        previousPageTitle: previousPageTitle,
      ),
    );
  }
}

class CupertinoStyleUsersView extends StatefulWidget {
  final bool showBackButton;
  final String? previousPageTitle;

  const CupertinoStyleUsersView({
    super.key,
    required this.showBackButton,
    this.previousPageTitle,
  });

  @override
  State<CupertinoStyleUsersView> createState() => _CupertinoStyleUsersViewState();
}

class _CupertinoStyleUsersViewState extends State<CupertinoStyleUsersView> {
  final _scrollController = ScrollController();
  late String _orderColumn;
  late String _orderDir;
  late UsersTableBloc _usersTableBloc;
  late SettingsBloc _settingsBloc;
  late ServerModel _server;
  late Completer<void> _refreshCompleter;
  bool _filterRefresh = true;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll);
    _usersTableBloc = context.read<UsersTableBloc>();
    _settingsBloc = context.read<SettingsBloc>();
    final settingsState = _settingsBloc.state as SettingsSuccess;

    _server = settingsState.appSettings.activeServer;

    final usersSort = settingsState.appSettings.usersSort.split('|');
    _orderColumn = usersSort[0];
    _orderDir = usersSort[1];

    _refreshCompleter = Completer<void>();

    context.read<UsersTableBloc>().add(
      UsersTableFetched(
        server: _server,
        orderColumn: _orderColumn,
        orderDir: _orderDir,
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
      listener: (context, state) {
        if (state is SettingsSuccess) {
          _server = state.appSettings.activeServer;

          _filterRefresh = true;

          context.read<UsersTableBloc>().add(
            UsersTableFetched(
              server: _server,
              orderColumn: _orderColumn,
              orderDir: _orderDir,
            ),
          );
        }
      },
      child: ListDetailLayout(
        dividerColor: CupertinoColors.separator.resolveFrom(context),
        routeBuilder: (builder) => CupertinoPageRoute(builder: builder),
        placeholderBuilder: (context) => const CupertinoStyleDetailPlaceholder(icon: CupertinoIcons.person_2),
        list: CupertinoStylePageScaffold(
          showBackButton: widget.showBackButton,
          previousPageTitle: widget.previousPageTitle,
          showServerSelect: true,
          trailing: _navBarActions(),
          middle: const Text(LocaleKeys.users_title).tr(),
          child: BlocConsumer<UsersTableBloc, UsersTableState>(
            listener: (context, state) {
              if (state.status != BlocStatus.initial) {
                _refreshCompleter.complete();
                _refreshCompleter = Completer();
                _filterRefresh = false;
              }
            },
            builder: (context, state) {
              if (state.users.isEmpty) {
                if (state.status == BlocStatus.failure) {
                  return _statusWidget(
                    child: CupertinoStyleStatusPage(
                      message: state.message ?? '',
                      suggestion: state.suggestion ?? '',
                    ),
                  );
                }
                if (state.status == BlocStatus.success) {
                  return _statusWidget(
                    child: CupertinoStyleStatusPage(
                      message: LocaleKeys.users_empty_message.tr(),
                    ),
                  );
                }
              }

              if (_filterRefresh && [BlocStatus.initial, BlocStatus.inProgress].contains(state.status)) {
                return const Center(
                  child: CupertinoActivityIndicator(),
                );
              }

              return CupertinoScrollbar(
                controller: _scrollController,
                child: CupertinoStyleRefreshPage(
                  scrollController: _scrollController,
                  onRefresh: () {
                    _usersTableBloc.add(
                      UsersTableFetched(
                        server: _server,
                        orderColumn: _orderColumn,
                        orderDir: _orderDir,
                        freshFetch: true,
                      ),
                    );

                    return _refreshCompleter.future;
                  },
                  sliver: SliverPadding(
                    padding: const EdgeInsetsGeometry.symmetric(horizontal: 8),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final itemIndex = index ~/ 2;

                          if (itemIndex >= state.users.length) {
                            return CupertinoStyleBottomLoader(
                              status: state.status,
                              failure: state.failure,
                              message: state.message,
                              suggestion: state.suggestion,
                              onTap: () {
                                _usersTableBloc.add(
                                  UsersTableFetched(
                                    server: _server,
                                    orderColumn: _orderColumn,
                                    orderDir: _orderDir,
                                  ),
                                );
                              },
                            );
                          }

                          if (index.isEven) {
                            final user = state.users[itemIndex];

                            return CupertinoStyleUserCard(
                              server: _server,
                              user: user,
                              details: UserDetails(user: user),
                              currentPageTitle: () => LocaleKeys.users_title.tr(),
                            );
                          } else {
                            return const Gap(8);
                          }
                        },
                        childCount: state.hasReachedMax || state.status == BlocStatus.initial
                            ? (state.users.length * 2) - 1
                            : (state.users.length * 2) + 1,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _statusWidget({required Widget child}) {
    return CupertinoStyleRefreshPage(
      onRefresh: () {
        if (_server.id == null) return Future.value();

        _filterRefresh = true;

        _usersTableBloc.add(
          UsersTableFetched(
            server: _server,
            orderColumn: _orderColumn,
            orderDir: _orderDir,
            freshFetch: true,
          ),
        );

        return _refreshCompleter.future;
      },
      sliver: CupertinoStyleSliverFillRemaining(child: child),
    );
  }

  @override
  void dispose() {
    if (!_refreshCompleter.isCompleted) _refreshCompleter.complete();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      _usersTableBloc.add(
        UsersTableFetched(
          server: _server,
          orderColumn: _orderColumn,
          orderDir: _orderDir,
        ),
      );
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  Widget _navBarActions() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CupertinoButton(
          padding: const EdgeInsets.all(8),
          child: const Icon(
            CupertinoIcons.arrow_up_arrow_down,
            color: ThemeHelper.cupertinoNavigationBarItemColor,
          ),
          onPressed: () async {
            Map<String, String>? usersSort = await showCupertinoStylePopup(
              context: context,
              builder: (_) => CupertinoStyleUsersFilterBottomSheet(
                orderColumn: _orderColumn,
                orderDir: _orderDir,
              ),
            );

            bool changed = false;

            if (usersSort != null && usersSort['orderColumn'] != _orderColumn) {
              _orderColumn = usersSort['orderColumn']!;
              changed = true;
            }
            if (usersSort != null && usersSort['orderDir'] != _orderDir) {
              _orderDir = usersSort['orderDir']!;
              changed = true;
            }

            if (changed) {
              _filterRefresh = true;
              _settingsBloc.add(SettingsUpdateUsersSort('$_orderColumn|$_orderDir'));
              _usersTableBloc.add(
                UsersTableFetched(
                  server: _server,
                  orderColumn: _orderColumn,
                  orderDir: _orderDir,
                  freshFetch: true,
                ),
              );
            }
          },
        ),
      ],
    );
  }
}
