import '../../features/graphs/presentation/bloc/graphs_bloc.dart' as graphs;
import '../../features/history/presentation/bloc/history_bloc.dart' as history;
import '../../features/history/presentation/bloc/individual_history_bloc.dart' as individual_history;
import '../../features/history/presentation/bloc/library_history_bloc.dart' as library_history;
import '../../features/history/presentation/bloc/user_history_bloc.dart' as user_history;
import '../../features/libraries/presentation/bloc/libraries_bloc.dart' as libraries;
import '../../features/libraries/presentation/bloc/library_media_bloc.dart' as library_media;
import '../../features/libraries/presentation/bloc/library_statistics_bloc.dart' as library_statistics;
import '../../features/statistics/presentation/bloc/statistics_bloc.dart' as statistics;
import '../../features/users/presentation/bloc/user_individual_bloc.dart' as user_individual;
import '../../features/users/presentation/bloc/user_statistics_bloc.dart' as user_statistics;
import '../../features/users/presentation/bloc/users_bloc.dart' as users;
import '../../features/users/presentation/bloc/users_table_bloc.dart' as users_table;

/// Empties every in-memory cache whose contents depend on the Show Archived
/// Data setting, so each page fetches again the next time it is opened.
void clearArchivableCaches() {
  // These blocs expect a server they have already loaded to keep an entry, so the lists are emptied, not removed.
  history.historyCache.updateAll((_, _) => []);
  history.hasReachedMaxCache = false;
  individual_history.individualHistoryCache.updateAll((_, _) => []);
  individual_history.hasReachedMaxCache.updateAll((_, _) => false);
  library_history.libraryHistoryCache.updateAll((_, _) => []);
  library_history.hasReachedMaxCache.updateAll((_, _) => false);
  user_history.userHistoryCache.updateAll((_, _) => []);
  user_history.hasReachedMaxCache.updateAll((_, _) => false);
  libraries.librariesCache.updateAll((_, _) => []);
  libraries.hasReachedMaxCache = false;
  statistics.statCache.updateAll((_, _) => []);
  statistics.hasReachedMaxCache = {};
  users_table.usersCache.updateAll((_, _) => []);
  users_table.hasReachedMaxCache = false;

  // These blocs treat any entry as loaded.
  library_media.libraryMediaInfoCache.clear();
  library_statistics.clearLibraryStatisticsCache();
  user_individual.userCache.clear();
  user_statistics.clearUserStatisticsCache();
  users.usersCache.clear();

  graphs.graphsCache = Map.of(graphs.defaultGraphs);

  // The selected user may be archived and no longer offered in the user filter.
  graphs.userIdCache = null;
  history.userIdCache = null;
}
