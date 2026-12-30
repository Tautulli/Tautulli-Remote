import 'dart:async';

import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/database/data/models/server_model.dart';
import 'package:tautulli_remote/core/error/failure.dart';
import 'package:tautulli_remote/features/history/data/models/history_model.dart';
import 'package:tautulli_remote/features/history/data/models/stream_data_model.dart';
import 'package:tautulli_remote/features/history/domain/usecases/history.dart';
import 'package:tautulli_remote/features/history/presentation/bloc/stream_data_bloc.dart';
import 'package:tautulli_remote/features/history/presentation/widgets/base/history_details_page_stream.dart';
import 'package:tautulli_remote/features/logging/domain/usecases/logging.dart';
import 'package:tautulli_remote/features/settings/presentation/bloc/settings_bloc.dart';

const _server = ServerModel(
  id: 1,
  sortIndex: 0,
  plexName: 'Home',
  plexIdentifier: 'home',
  tautulliId: 'home',
  primaryConnectionAddress: 'http://home',
  primaryConnectionProtocol: 'http',
  primaryConnectionDomain: 'home',
  deviceToken: 'token',
  primaryActive: true,
  pushRegistered: false,
  plexPass: false,
  customHeaders: [],
);

class _History extends Fake implements History {
  @override
  Future<Either<Failure, Tuple2<StreamDataModel, bool>>> getStreamData({
    required String tautulliId,
    required int? rowId,
  }) async => Left(TimeoutFailure());
}

class _Logging extends Fake implements Logging {
  @override
  void error(String text) {}
}

class _SettingsBloc extends Fake implements SettingsBloc {}

void main() {
  testWidgets('The Stream tab shows the failure of its request', (tester) async {
    final bloc = StreamDataBloc(history: _History(), logging: _Logging(), settingsBloc: _SettingsBloc());
    Failure? shown;

    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: HistoryDetailsPageStream(
          history: const HistoryModel(),
          titleColor: const Color(0xffffffff),
          loadingIndicator: const SizedBox(),
          failureBuilder: (failure) {
            shown = failure;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(shown, isNull);

    bloc.add(const StreamDataFetched(server: _server, rowId: 1));
    await tester.pumpAndSettle();
    expect(shown, TimeoutFailure());

    await tester.pumpWidget(const SizedBox());
    unawaited(bloc.close());
    await tester.pump();
  });
}
