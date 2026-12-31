import 'package:f_logs/f_logs.dart';
import 'package:tautulli_remote/features/graphs/presentation/bloc/graphs_bloc.dart' as graphs;
import 'package:tautulli_remote/features/history/presentation/bloc/history_bloc.dart' as history;
import 'package:tautulli_remote/features/history/presentation/bloc/individual_history_bloc.dart' as individual_history;
import 'package:tautulli_remote/features/history/presentation/bloc/library_history_bloc.dart' as library_history;
import 'package:tautulli_remote/features/history/presentation/bloc/search_history_bloc.dart' as search_history;
import 'package:tautulli_remote/features/history/presentation/bloc/user_history_bloc.dart' as user_history;
import 'package:tautulli_remote/features/libraries/presentation/bloc/libraries_bloc.dart' as libraries;
import 'package:tautulli_remote/features/libraries/presentation/bloc/library_media_bloc.dart' as library_media;
import 'package:tautulli_remote/features/libraries/presentation/bloc/library_statistics_bloc.dart'
    as library_statistics;
import 'package:tautulli_remote/features/logging/presentation/bloc/logging_bloc.dart' as logging;
import 'package:tautulli_remote/features/media/presentation/bloc/children_metadata_bloc.dart' as children_metadata;
import 'package:tautulli_remote/features/media/presentation/bloc/metadata_bloc.dart' as metadata;
import 'package:tautulli_remote/features/recently_added/presentation/bloc/library_recently_added_bloc.dart'
    as library_recently_added;
import 'package:tautulli_remote/features/recently_added/presentation/bloc/recently_added_bloc.dart' as recently_added;
import 'package:tautulli_remote/features/settings/presentation/bloc/register_device_bloc.dart' as register_device;
import 'package:tautulli_remote/features/settings/presentation/bloc/registration_headers_bloc.dart'
    as registration_headers;
import 'package:tautulli_remote/features/statistics/presentation/bloc/statistics_bloc.dart' as statistics;
import 'package:tautulli_remote/features/users/presentation/bloc/user_individual_bloc.dart' as user_individual;
import 'package:tautulli_remote/features/users/presentation/bloc/user_statistics_bloc.dart' as user_statistics;
import 'package:tautulli_remote/features/users/presentation/bloc/users_bloc.dart' as users;
import 'package:tautulli_remote/features/users/presentation/bloc/users_table_bloc.dart' as users_table;

/// Puts the variables that the blocs keep outside their classes back to how they are at launch. Each import prefix is
/// the file name without `_bloc`, which `bloc_caches_test.dart` relies on.
void resetBlocCaches() {
  children_metadata.childrenCache = {};

  graphs.userIdCache = null;
  graphs.tautulliIdCache = null;
  graphs.yAxisCache = null;
  graphs.timeRangeCache = null;
  graphs.graphsCache = Map.of(graphs.defaultGraphs);

  history.tautulliIdCache = null;
  history.userIdCache = null;
  history.movieMediaTypeCache = null;
  history.episodeMediaTypeCache = null;
  history.trackMediaTypeCache = null;
  history.liveMediaTypeCache = null;
  history.directPlayDecisionCache = null;
  history.directStreamDecisionCache = null;
  history.transcodeDecisionCache = null;
  history.historyCache = {};
  history.hasReachedMaxCache = false;

  individual_history.individualHistoryCache = {};
  individual_history.hasReachedMaxCache = {};

  libraries.tautulliIdCache = null;
  libraries.orderColumnCache = null;
  libraries.orderDirCache = null;
  libraries.librariesCache = {};
  libraries.hasReachedMaxCache = false;

  library_history.libraryHistoryCache = {};
  library_history.hasReachedMaxCache = {};

  library_media.libraryMediaInfoCache = {};

  library_recently_added.recentlyAddedCache = {};

  library_statistics.clearLibraryStatisticsCache();

  logging.logCache = [];
  logging.levelCache = LogLevel.ALL;

  metadata.metadataCache = {};

  recently_added.tautulliIdCache = null;
  recently_added.recentlyAddedCache = {};
  recently_added.hasReachedMaxCache = false;

  register_device.primaryConnectionAddressCache = null;
  register_device.secondaryConnectionAddressCache = null;
  register_device.deviceTokenCache = null;
  register_device.customHeadersCache = [];

  registration_headers.headerListCache = [];

  search_history.searchStringCache = null;

  statistics.tautulliIdCache = null;
  statistics.statCache = {};
  statistics.hasReachedMaxCache = {};
  statistics.statsTypeCache = null;
  statistics.timeRangeCache = null;

  user_history.userHistoryCache = {};
  user_history.hasReachedMaxCache = {};

  user_individual.userCache = {};

  user_statistics.clearUserStatisticsCache();

  users.usersCache = {};

  users_table.tautulliIdCache = null;
  users_table.usersCache = {};
  users_table.hasReachedMaxCache = false;
}
