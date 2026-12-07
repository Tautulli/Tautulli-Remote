import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/database/data/models/server_model.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/helpers/failure_helper.dart';
import '../../../../core/types/bloc_status.dart';
import '../../../logging/domain/usecases/logging.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../../data/models/user_model.dart';
import '../../domain/usecases/users.dart';

part 'users_event.dart';
part 'users_state.dart';

Map<String, List<UserModel>> usersCache = {};

class UsersBloc extends Bloc<UsersEvent, UsersState> {
  final Users users;
  final Logging logging;
  final SettingsBloc settingsBloc;

  UsersBloc({
    required this.users,
    required this.logging,
    required this.settingsBloc,
  }) : super(const UsersState(users: [])) {
    on<UsersFetched>(_onUsersFetched);
  }

  Future<void> _onUsersFetched(
    UsersFetched event,
    Emitter<UsersState> emit,
  ) async {
    if (usersCache.containsKey(event.server.tautulliId)) {
      return emit(
        state.copyWith(
          status: BlocStatus.success,
          users: usersCache[event.server.tautulliId],
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: BlocStatus.initial,
          users: const [],
        ),
      );

      final failureOrUsers = await users.getUserNames(
        tautulliId: event.server.tautulliId,
      );

      failureOrUsers.fold(
        (failure) {
          logging.error('Users :: Failed to fetch users [$failure]');

          return emit(
            state.copyWith(
              status: BlocStatus.failure,
              users: const [],
              failure: failure,
              message: FailureHelper.mapFailureToMessage(failure),
              suggestion: FailureHelper.mapFailureToSuggestion(failure),
            ),
          );
        },
        (users) {
          settingsBloc.add(
            SettingsUpdatePrimaryActive(
              tautulliId: event.server.tautulliId,
              primaryActive: users.value2,
            ),
          );

          // The page was closed mid-fetch, so the cache may have been cleared or be in use by a newer fetch.
          if (emit.isDone) return;

          users.value1.sort(
            ((a, b) => (a.friendlyName ?? '').compareTo(b.friendlyName ?? '')),
          );

          usersCache[event.server.tautulliId] = users.value1;

          return emit(
            state.copyWith(
              status: BlocStatus.success,
              users: usersCache[event.server.tautulliId],
            ),
          );
        },
      );
    }
  }
}
