import 'package:badges/badges.dart' as badges;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quiver/strings.dart';

import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/pages/material/material_style_status_page.dart';
import '../../../../../core/types/bloc_status.dart';
import '../../../../../core/widgets/material/material_style_bottom_loader.dart';
import '../../../../../core/widgets/material/material_style_page_body.dart';
import '../../../../../dependency_injection.dart' as di;
import '../../../../../translations/locale_keys.g.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../../users/presentation/bloc/users_bloc.dart';
import '../../bloc/search_history_bloc.dart';
import '../../../../../core/widgets/material/bottom_sheets/material_style_user_filter_bottom_sheet.dart';
import '../../widgets/material/bottom_sheets/material_style_history_actions_bottom_sheet.dart';
import '../../widgets/material/bottom_sheets/material_style_history_filter_bottom_sheet.dart';
import '../../widgets/material/material_style_history_card.dart';

class MaterialStyleHistorySearchPage extends StatelessWidget {
  const MaterialStyleHistorySearchPage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di.sl<SearchHistoryBloc>(param1: context.read<SettingsBloc>()),
      child: const MaterialStyleHistorySearchView(),
    );
  }
}

class MaterialStyleHistorySearchView extends StatefulWidget {
  const MaterialStyleHistorySearchView({
    super.key,
  });

  @override
  State<MaterialStyleHistorySearchView> createState() => _MaterialStyleHistorySearchViewState();
}

class _MaterialStyleHistorySearchViewState extends State<MaterialStyleHistorySearchView> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _hasContent = false;
  final _scrollController = ScrollController();
  late ServerModel _server;
  late SearchHistoryBloc _searchHistoryBloc;
  late SettingsBloc _settingsBloc;
  int _userId = -1;
  bool _movieMediaType = true;
  bool _episodeMediaType = true;
  bool _trackMediaType = true;
  bool _liveMediaType = true;
  bool _directPlayDecision = true;
  bool _directStreamDecision = true;
  bool _transcodeDecision = true;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll);
    _searchHistoryBloc = context.read<SearchHistoryBloc>();
    _settingsBloc = context.read<SettingsBloc>();
    final settingsState = _settingsBloc.state as SettingsSuccess;

    _server = settingsState.appSettings.activeServer;
  }

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return Scaffold(
      appBar: AppBar(
        forceMaterialTransparency: true,
        titleSpacing: 0,
        title: _appBarTitle(),
        actions: _appBarActions(),
      ),
      body: BlocBuilder<SearchHistoryBloc, SearchHistoryState>(
        builder: (context, searchState) {
          return MaterialStylePageBody(
            child: Builder(
              builder: (context) {
                if (searchState.status == BlocStatus.inProgress) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  );
                }

                if (searchState.history.isEmpty) {
                  if (searchState.status == BlocStatus.failure) {
                    return MaterialStyleStatusPage(
                      scrollable: true,
                      message: searchState.message ?? '',
                      suggestion: searchState.suggestion ?? '',
                    );
                  }
                  if (searchState.status == BlocStatus.success) {
                    return MaterialStyleStatusPage(
                      scrollable: true,
                      message: LocaleKeys.history_empty_message.tr(),
                    );
                  }
                }

                return ListView.separated(
                  controller: _scrollController,
                  padding: EdgeInsets.fromLTRB(8, 8, 8, 8 + MediaQuery.paddingOf(context).bottom),
                  itemCount: searchState.hasReachedMax || searchState.status == BlocStatus.initial
                      ? searchState.history.length
                      : searchState.history.length + 1,
                  separatorBuilder: (context, index) => const Gap(8),
                  itemBuilder: (context, index) {
                    if (index >= searchState.history.length) {
                      return MaterialStyleBottomLoader(
                        status: searchState.status,
                        failure: searchState.failure,
                        message: searchState.message,
                        suggestion: searchState.suggestion,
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

                    final history = searchState.history[index];

                    return MaterialStyleHistoryCard(
                      server: _server,
                      history: history,
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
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

  Widget _appBarTitle() {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, settingsState) {
        settingsState as SettingsSuccess;

        return TextField(
          controller: _textController,
          focusNode: _focusNode,
          autofocus: true,
          style: const TextStyle(
            fontSize: 18,
          ),
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.only(top: 11),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide.none,
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide.none,
            ),
            hintText: LocaleKeys.search_history_title.tr(),
            suffixIcon: SizedBox(
              width: 20,
              height: 20,
              child: IconButton(
                icon: FaIcon(
                  FontAwesomeIcons.xmark,
                  color: isNotEmpty(_textController.text)
                      ? Theme.of(context).colorScheme.onSurface
                      : Colors.transparent,
                  size: 20,
                ),
                onPressed: isNotEmpty(_textController.text)
                    ? () {
                        setState(() {
                          _textController.text = '';
                          _hasContent = false;
                        });
                        _searchHistoryBloc.add(SearchHistoryClear());
                        FocusScope.of(context).requestFocus(_focusNode);
                      }
                    : null,
              ),
            ),
          ),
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
              context.read<SearchHistoryBloc>().add(
                SearchHistoryFetched(
                  server: settingsState.appSettings.activeServer,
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
        );
      },
    );
  }

  List<Widget> _appBarActions() {
    return [
      IconButton(
        tooltip: LocaleKeys.history_actions_title.tr(),
        icon: badges.Badge(
          showBadge: _userId != -1 || _filterOptionSelected(),
          badgeAnimation: const badges.BadgeAnimation.fade(toAnimate: false),
          position: badges.BadgePosition.bottomEnd(bottom: -3, end: -3),
          badgeStyle: badges.BadgeStyle(
            badgeColor: Theme.of(context).colorScheme.primary,
            borderSide: BorderSide(
              width: 2,
              color: Theme.of(context).colorScheme.surface,
            ),
          ),
          child: FaIcon(
            FontAwesomeIcons.sliders,
            size: 20,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        onPressed: () async {
          final result = await showModalBottomSheet<String>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            builder: (_) => BlocProvider.value(
              value: context.read<UsersBloc>(),
              child: MaterialStyleHistoryActionsBottomSheet(
                userId: _userId,
                filterApplied: _filterOptionSelected(),
              ),
            ),
          );

          if (!mounted) return;

          if (result == 'user') {
            final newUserId = await showModalBottomSheet<int>(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              builder: (_) => BlocProvider.value(
                value: context.read<UsersBloc>(),
                child: MaterialStyleUserFilterBottomSheet(
                  initialValue: _userId,
                ),
              ),
            );

            if (!mounted) return;

            if (newUserId != null && newUserId != _userId) {
              setState(() {
                _userId = newUserId;
              });

              if (isNotBlank(_textController.text)) {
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
          } else if (result == 'filter') {
            final updatedMap = await showModalBottomSheet<Map<String, bool>>(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              builder: (_) => MaterialStyleHistoryFilterBottomSheet(
                filterMap: {
                  'movie': _movieMediaType,
                  'episode': _episodeMediaType,
                  'track': _trackMediaType,
                  'live': _liveMediaType,
                  'directPlay': _directPlayDecision,
                  'directStream': _directStreamDecision,
                  'transcode': _transcodeDecision,
                },
              ),
            );

            if (!mounted) return;

            if (updatedMap != null) {
              setState(() {
                _movieMediaType = updatedMap['movie'] ?? true;
                _episodeMediaType = updatedMap['episode'] ?? true;
                _trackMediaType = updatedMap['track'] ?? true;
                _liveMediaType = updatedMap['live'] ?? true;
                _directPlayDecision = updatedMap['directPlay'] ?? true;
                _directStreamDecision = updatedMap['directStream'] ?? true;
                _transcodeDecision = updatedMap['transcode'] ?? true;
              });

              if (isNotBlank(_textController.text)) {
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
          } else if (result == 'clear') {
            setState(() {
              _userId = -1;
              _movieMediaType = true;
              _episodeMediaType = true;
              _trackMediaType = true;
              _liveMediaType = true;
              _directPlayDecision = true;
              _directStreamDecision = true;
              _transcodeDecision = true;
            });

            if (isNotBlank(_textController.text)) {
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
    ];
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
}
