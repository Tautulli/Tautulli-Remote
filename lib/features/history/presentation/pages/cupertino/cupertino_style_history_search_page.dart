import 'dart:async';

import 'package:badges/badges.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:quiver/strings.dart';

import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/helpers/theme_helper.dart';
import '../../../../../core/pages/cupertino/cupertino_style_status_page.dart';
import '../../../../../core/types/bloc_status.dart';
import '../../../../../core/widgets/cupertino/bottom_sheets/cupertino_style_user_filter_bottom_sheet.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_bottom_loader.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_page_scaffold.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_refresh_page.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_sliver_fill_remaining.dart';
import '../../../../../dependency_injection.dart' as di;
import '../../../../../translations/locale_keys.g.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../../users/presentation/bloc/users_bloc.dart';
import '../../bloc/search_history_bloc.dart';
import '../../widgets/cupertino/bottom_sheets/cupertino_style_history_actions_bottom_sheet.dart';
import '../../widgets/cupertino/bottom_sheets/cupertino_style_history_filter_bottom_sheet.dart';
import '../../widgets/cupertino/cupertino_style_history_card.dart';

class CupertinoStyleHistorySearchPage extends StatelessWidget {
  final bool showBackButton;
  final String? previousPageTitle;
  final FocusNode focusNode;

  const CupertinoStyleHistorySearchPage({
    super.key,
    this.showBackButton = true,
    this.previousPageTitle,
    required this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di.sl<SearchHistoryBloc>(param1: context.read<SettingsBloc>()),
      child: CupertinoStyleHistorySearchView(
        showBackButton: showBackButton,
        previousPageTitle: previousPageTitle,
        focusNode: focusNode,
      ),
    );
  }
}

class CupertinoStyleHistorySearchView extends StatefulWidget {
  final bool showBackButton;
  final String? previousPageTitle;
  final FocusNode focusNode;

  const CupertinoStyleHistorySearchView({
    super.key,
    required this.showBackButton,
    this.previousPageTitle,
    required this.focusNode,
  });

  @override
  State<CupertinoStyleHistorySearchView> createState() => _CupertinoStyleHistorySearchViewState();
}

class _CupertinoStyleHistorySearchViewState extends State<CupertinoStyleHistorySearchView> {
  bool _firstPageLoad = true;
  final TextEditingController _textController = TextEditingController();
  FocusNode get _focusNode => widget.focusNode;

  bool _hasContent = false;
  final _scrollController = ScrollController();
  late ServerModel _server;
  late SearchHistoryBloc _searchHistoryBloc;
  late SettingsBloc _settingsBloc;
  int _userId = -1;
  Map<String, bool> _filterMap = {};
  bool _movieMediaType = true;
  bool _episodeMediaType = true;
  bool _trackMediaType = true;
  bool _liveMediaType = true;
  bool _directPlayDecision = true;
  bool _directStreamDecision = true;
  bool _transcodeDecision = true;
  late Completer<void> _refreshCompleter;
  bool _filterRefresh = true;
  Animation<double>? _routeAnimation;
  AnimationStatusListener? _routeAnimationListener;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll);
    _searchHistoryBloc = context.read<SearchHistoryBloc>();
    _settingsBloc = context.read<SettingsBloc>();
    final settingsState = _settingsBloc.state as SettingsSuccess;

    _server = settingsState.appSettings.activeServer;

    _refreshCompleter = Completer<void>();

    // Only brings up the keyboard after the page is loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _routeAnimation = ModalRoute.of(context)?.animation;

      if (_routeAnimation == null || _routeAnimation!.isCompleted) {
        _focusNode.requestFocus();
      } else {
        _routeAnimationListener = (AnimationStatus status) {
          if (!mounted) return;
          if (status == AnimationStatus.completed) {
            _focusNode.requestFocus();
            _routeAnimation!.removeStatusListener(_routeAnimationListener!);
            _routeAnimationListener = null;
          }
        };
        _routeAnimation!.addStatusListener(_routeAnimationListener!);
      }
    });
  }

  Future<void> _onBeforePop() async {
    if (!_focusNode.hasFocus) return;
    _focusNode.unfocus();
    await Future<void>.delayed(const Duration(milliseconds: 390));
  }

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return CupertinoStylePageScaffold(
      showBackButton: widget.showBackButton,
      previousPageTitle: widget.previousPageTitle,
      onBeforePop: _onBeforePop,
      middle: const Text(LocaleKeys.search_history_title).tr(),
      trailing: _navBarActions(),
      child: BlocConsumer<SearchHistoryBloc, SearchHistoryState>(
        listener: (context, state) {
          if (_firstPageLoad && state.status != BlocStatus.initial) {
            _firstPageLoad = false;
          }

          if ([BlocStatus.success, BlocStatus.failure].contains(state.status)) {
            _refreshCompleter.complete();
            _refreshCompleter = Completer();
            _filterRefresh = false;
          }
        },
        builder: (context, state) {
          if (_firstPageLoad) {
            return _searchBar();
          }

          if (state.history.isEmpty) {
            if (state.status == BlocStatus.failure) {
              return Column(
                children: [
                  _searchBar(),
                  Expanded(
                    child: _statusWidget(
                      child: CupertinoStyleStatusPage(
                        message: state.message ?? '',
                        suggestion: state.suggestion ?? '',
                      ),
                    ),
                  ),
                ],
              );
            }
            if (state.status == BlocStatus.success) {
              return Column(
                children: [
                  _searchBar(),
                  Expanded(
                    child: _statusWidget(
                      child: CupertinoStyleStatusPage(
                        message: LocaleKeys.history_empty_message.tr(),
                      ),
                    ),
                  ),
                ],
              );
            }
          }

          if (_filterRefresh && [BlocStatus.initial, BlocStatus.inProgress].contains(state.status)) {
            return Column(
              children: [
                _searchBar(),
                const Expanded(
                  child: Center(
                    child: CupertinoActivityIndicator(),
                  ),
                ),
              ],
            );
          }

          return Column(
            children: [
              _searchBar(),
              Expanded(
                child: CupertinoScrollbar(
                  controller: _scrollController,
                  child: CupertinoStyleRefreshPage(
                    scrollController: _scrollController,
                    onRefresh: null,
                    sliver: SliverPadding(
                      padding: const EdgeInsetsGeometry.symmetric(horizontal: 8),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final itemIndex = index ~/ 2;

                            if (itemIndex >= state.history.length) {
                              return CupertinoStyleBottomLoader(
                                status: state.status,
                                failure: state.failure,
                                message: state.message,
                                suggestion: state.suggestion,
                                onTap: () {
                                  _searchHistoryBloc.add(
                                    SearchHistoryFetched(
                                      server: _server,
                                      userId: _userId,
                                      movieMediaType: _movieMediaType,
                                      episodeMediaType: _episodeMediaType,
                                      trackMediaType: _trackMediaType,
                                      liveMediaType: _liveMediaType,
                                      directPlayDecision: _directPlayDecision,
                                      directStreamDecision: _directStreamDecision,
                                      transcodeDecision: _transcodeDecision,
                                    ),
                                  );
                                },
                              );
                            }

                            if (index.isEven) {
                              final history = state.history[itemIndex];

                              return CupertinoStyleHistoryCard(
                                server: _server,
                                history: history,
                                viewMediaEnabled: history.live != true,
                              );
                            } else {
                              return const Gap(8);
                            }
                          },
                          childCount: state.hasReachedMax || state.status == BlocStatus.initial
                              ? (state.history.length * 2) - 1
                              : (state.history.length * 2) + 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _statusWidget({required Widget child}) {
    return CupertinoStyleRefreshPage(
      onRefresh: null,
      sliver: CupertinoStyleSliverFillRemaining(child: child),
    );
  }

  @override
  void dispose() {
    if (!_refreshCompleter.isCompleted) _refreshCompleter.complete();
    if (_routeAnimationListener != null) {
      _routeAnimation?.removeStatusListener(_routeAnimationListener!);
    }
    _textController.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      _searchHistoryBloc.add(
        SearchHistoryFetched(
          server: _server,
          userId: _userId,
          movieMediaType: _movieMediaType,
          episodeMediaType: _episodeMediaType,
          trackMediaType: _trackMediaType,
          liveMediaType: _liveMediaType,
          directPlayDecision: _directPlayDecision,
          directStreamDecision: _directStreamDecision,
          transcodeDecision: _transcodeDecision,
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

  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: CupertinoSearchTextField(
        controller: _textController,
        focusNode: _focusNode,
        autocorrect: false,
        onSuffixTap: isNotEmpty(_textController.text)
            ? () {
                setState(() {
                  _textController.text = '';
                  _hasContent = false;
                  _firstPageLoad = true;
                });
                _searchHistoryBloc.add(SearchHistoryClear());
                FocusScope.of(context).requestFocus(_focusNode);
              }
            : null,
        onChanged: (value) {
          if (!_hasContent) {
            setState(() {
              _hasContent = true;
            });
          }

          if (_hasContent && value == '') {
            setState(() {
              _hasContent = false;
            });
          }
        },
        onSubmitted: (value) {
          if (isNotBlank(value)) {
            setState(() {
              _filterRefresh = true;
            });

            _searchHistoryBloc.add(
              SearchHistoryFetched(
                server: _server,
                userId: _userId,
                movieMediaType: _movieMediaType,
                episodeMediaType: _episodeMediaType,
                trackMediaType: _trackMediaType,
                liveMediaType: _liveMediaType,
                directPlayDecision: _directPlayDecision,
                directStreamDecision: _directStreamDecision,
                transcodeDecision: _transcodeDecision,
                search: value,
                freshFetch: true,
              ),
            );
          }
        },
      ),
    );
  }

  bool _filterOptionSelected() {
    return !_movieMediaType ||
        !_episodeMediaType ||
        !_trackMediaType ||
        !_liveMediaType ||
        !_directPlayDecision ||
        !_directStreamDecision ||
        !_transcodeDecision;
  }

  Widget _navBarActions() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CupertinoButton(
          padding: const EdgeInsets.all(8),
          child: Badge(
            showBadge: _userId != -1 || _filterOptionSelected(),
            badgeAnimation: const BadgeAnimation.fade(toAnimate: false),
            position: BadgePosition.bottomEnd(bottom: -3, end: -3),
            badgeStyle: BadgeStyle(
              badgeColor: CupertinoTheme.of(context).primaryColor,
              borderSide: BorderSide(
                width: 2,
                color: CupertinoTheme.of(context).scaffoldBackgroundColor,
              ),
            ),
            child: const Icon(
              CupertinoIcons.slider_horizontal_3,
              color: ThemeHelper.cupertinoNavigationBarItemColor,
            ),
          ),
          onPressed: () async {
            _focusNode.unfocus();

            String? result = await showCupertinoModalPopup(
              context: context,
              builder: (_) => BlocProvider.value(
                value: context.read<UsersBloc>(),
                child: CupertinoStyleHistoryActionsBottomSheet(
                  userId: _userId,
                  filterApplied: _filterOptionSelected(),
                ),
              ),
            );

            if (!mounted) return;

            if (result == 'user') {
              int? newUserId = await showCupertinoModalPopup(
                context: context,
                builder: (_) => BlocProvider.value(
                  value: context.read<UsersBloc>(),
                  child: CupertinoStyleUserFilterBottomSheet(
                    initialValue: _userId,
                  ),
                ),
              );

              if (!mounted) return;

              if (newUserId != null && newUserId != _userId) {
                setState(() {
                  _userId = newUserId;

                  if (!_firstPageLoad) {
                    _filterRefresh = true;

                    _searchHistoryBloc.add(
                      SearchHistoryFetched(
                        server: _server,
                        userId: _userId,
                        movieMediaType: _movieMediaType,
                        episodeMediaType: _episodeMediaType,
                        trackMediaType: _trackMediaType,
                        liveMediaType: _liveMediaType,
                        directPlayDecision: _directPlayDecision,
                        directStreamDecision: _directStreamDecision,
                        transcodeDecision: _transcodeDecision,
                        freshFetch: true,
                      ),
                    );
                  }
                });
              }
            }
            if (result == 'filter') {
              final Map<String, bool>? updatedMap = await showCupertinoModalPopup<Map<String, bool>>(
                context: context,
                builder: (_) => CupertinoStyleHistoryFilterBottomSheet(
                  filterMap: _filterMap,
                ),
              );

              if (!mounted) return;

              if (updatedMap != null) {
                _filterMap = updatedMap;
                setState(() {
                  _movieMediaType = _filterMap['movie'] ?? true;
                  _episodeMediaType = _filterMap['episode'] ?? true;
                  _trackMediaType = _filterMap['track'] ?? true;
                  _liveMediaType = _filterMap['live'] ?? true;
                  _directPlayDecision = _filterMap['directPlay'] ?? true;
                  _directStreamDecision = _filterMap['directStream'] ?? true;
                  _transcodeDecision = _filterMap['transcode'] ?? true;
                });

                if (!_firstPageLoad) {
                  setState(() {
                    _filterRefresh = true;
                  });

                  _searchHistoryBloc.add(
                    SearchHistoryFetched(
                      server: _server,
                      userId: _userId,
                      movieMediaType: _movieMediaType,
                      episodeMediaType: _episodeMediaType,
                      trackMediaType: _trackMediaType,
                      liveMediaType: _liveMediaType,
                      directPlayDecision: _directPlayDecision,
                      directStreamDecision: _directStreamDecision,
                      transcodeDecision: _transcodeDecision,
                      freshFetch: true,
                    ),
                  );
                }
              }
            }
            if (result == 'clear') {
              setState(() {
                _userId = -1;

                _movieMediaType = true;
                _episodeMediaType = true;
                _trackMediaType = true;
                _liveMediaType = true;
                _directPlayDecision = true;
                _directStreamDecision = true;
                _transcodeDecision = true;

                _filterMap = {
                  'movie': _movieMediaType,
                  'episode': _episodeMediaType,
                  'track': _trackMediaType,
                  'live': _liveMediaType,
                  'directPlay': _directPlayDecision,
                  'directStream': _directStreamDecision,
                  'transcode': _transcodeDecision,
                };
              });

              if (!_firstPageLoad) {
                setState(() {
                  _filterRefresh = true;
                });

                _searchHistoryBloc.add(
                  SearchHistoryFetched(
                    server: _server,
                    userId: _userId,
                    movieMediaType: _movieMediaType,
                    episodeMediaType: _episodeMediaType,
                    trackMediaType: _trackMediaType,
                    liveMediaType: _liveMediaType,
                    directPlayDecision: _directPlayDecision,
                    directStreamDecision: _directStreamDecision,
                    transcodeDecision: _transcodeDecision,
                    freshFetch: true,
                  ),
                );
              }
            }
          },
        ),
      ],
    );
  }
}
