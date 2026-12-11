import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/database/data/models/server_model.dart';
import '../../../../core/helpers/failure_helper.dart';
import '../../../../core/types/bloc_status.dart';
import '../../../logging/domain/usecases/logging.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../../data/models/stream_data_model.dart';
import '../../domain/usecases/history.dart';

part 'stream_data_event.dart';
part 'stream_data_state.dart';

class StreamDataBloc extends Bloc<StreamDataEvent, StreamDataState> {
  final History history;
  final Logging logging;
  final SettingsBloc settingsBloc;

  StreamDataBloc({
    required this.history,
    required this.logging,
    required this.settingsBloc,
  }) : super(const StreamDataState()) {
    on<StreamDataFetched>(_onStreamDataFetched);
  }

  Future<void> _onStreamDataFetched(
    StreamDataFetched event,
    Emitter<StreamDataState> emit,
  ) async {
    emit(state.copyWith(status: BlocStatus.inProgress));

    final failureOrStreamData = await history.getStreamData(
      tautulliId: event.server.tautulliId,
      rowId: event.rowId,
    );

    failureOrStreamData.fold(
      (failure) {
        logging.error('History :: Failed to fetch stream data for row ${event.rowId} [$failure]');

        emit(
          state.copyWith(
            status: BlocStatus.failure,
            message: FailureHelper.mapFailureToMessage(failure),
            suggestion: FailureHelper.mapFailureToSuggestion(failure),
          ),
        );
      },
      (streamData) {
        settingsBloc.add(
          SettingsUpdatePrimaryActive(
            tautulliId: event.server.tautulliId,
            primaryActive: streamData.value2,
          ),
        );

        emit(
          state.copyWith(
            status: BlocStatus.success,
            streamData: streamData.value1,
          ),
        );
      },
    );
  }
}
