import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rate_my_app/rate_my_app.dart';
import 'package:tautulli_remote/core/database/data/models/server_model.dart';
import 'package:tautulli_remote/core/error/failure.dart';
import 'package:tautulli_remote/core/helpers/failure_helper.dart';
import 'package:tautulli_remote/core/rate_app/rate_app.dart';
import 'package:tautulli_remote/core/types/app_style.dart';
import 'package:tautulli_remote/core/types/media_type.dart';
import 'package:tautulli_remote/core/types/playback_state.dart';
import 'package:tautulli_remote/core/types/stream_decision.dart';
import 'package:tautulli_remote/dependency_injection.dart' as di;
import 'package:tautulli_remote/features/activity/data/models/activity_model.dart';
import 'package:tautulli_remote/features/activity/domain/usecases/activity.dart';
import 'package:tautulli_remote/features/activity/presentation/bloc/activity_bloc.dart';
import 'package:tautulli_remote/features/activity/presentation/pages/cupertino/cupertino_style_activity_page.dart';
import 'package:tautulli_remote/features/activity/presentation/pages/material/material_style_activity_page.dart';
import 'package:tautulli_remote/features/activity/presentation/widgets/base/activity_info_card_streams_info.dart';
import 'package:tautulli_remote/features/announcements/presentation/bloc/announcements_bloc.dart';
import 'package:tautulli_remote/features/image_url/domain/usecases/image_url.dart';
import 'package:tautulli_remote/features/logging/domain/usecases/logging.dart';
import 'package:tautulli_remote/features/settings/data/models/app_settings_model.dart';
import 'package:tautulli_remote/features/settings/domain/usecases/settings.dart';
import 'package:tautulli_remote/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:tautulli_remote/translations/locale_keys.g.dart';

ServerModel _server(int id, String name) => ServerModel(
  id: id,
  sortIndex: id,
  plexName: name,
  plexIdentifier: name,
  tautulliId: name,
  primaryConnectionAddress: 'http://$name',
  primaryConnectionProtocol: 'http',
  primaryConnectionDomain: name,
  deviceToken: 'token',
  primaryActive: true,
  pushRegistered: false,
  plexPass: false,
  customHeaders: const [],
);

final _servers = [_server(0, 'a'), _server(1, 'b')];

const _stream = ActivityModel(
  sessionKey: 1,
  state: PlaybackState.playing,
  mediaType: MediaType.movie,
  title: 'Movie',
  transcodeDecision: StreamDecision.directPlay,
);

typedef _Result = Either<Failure, Tuple2<List<ActivityModel>, bool>>;

/// Requests stay in flight until [answer] completes them.
class _Activity extends Fake implements Activity {
  final Map<String, Completer<_Result>> _pending = {};

  @override
  Future<_Result> getActivity({required String tautulliId, int? sessionKey, String? sessionId}) =>
      (_pending[tautulliId] ??= Completer()).future;

  void answer(_Result a, _Result b) {
    _pending.remove('a')?.complete(a);
    _pending.remove('b')?.complete(b);
  }
}

class _Settings extends Fake implements Settings {
  @override
  String getHomePage() => 'activity';

  @override
  int getRefreshRate() => 0;
}

class _ImageUrl extends Fake implements ImageUrl {}

class _Logging extends Fake implements Logging {
  @override
  void error(String text) {}
}

class _RateApp extends Fake implements RateMyApp {
  @override
  Future<void> init() async {}

  @override
  bool get shouldOpenDialog => false;
}

class _AppSettings extends Fake implements AppSettingsModel {
  @override
  final AppStyle appStyle;

  @override
  final bool multiserverActivity;

  _AppSettings(this.appStyle, this.multiserverActivity);

  @override
  ServerModel get activeServer => _servers.first;

  @override
  bool get appUpdateAvailable => false;

  @override
  bool get disableImageBackgrounds => true;

  @override
  bool get doubleBackToExit => false;

  @override
  bool get maskSensitiveInfo => false;

  @override
  int get refreshRate => 0;

  @override
  bool get wizardComplete => true;
}

class _SettingsBloc extends Fake implements SettingsBloc {
  @override
  final SettingsState state;

  _SettingsBloc(AppSettingsModel appSettings) : state = SettingsSuccess(serverList: _servers, appSettings: appSettings);

  @override
  Stream<SettingsState> get stream => const Stream.empty();

  @override
  void add(SettingsEvent event) {}
}

class _AnnouncementsBloc extends Fake implements AnnouncementsBloc {
  @override
  AnnouncementsState get state => AnnouncementsInitial();

  @override
  Stream<AnnouncementsState> get stream => const Stream.empty();
}

final _nothingPlaying = find.textContaining(LocaleKeys.activity_empty_message);
final _failure = find.textContaining(FailureHelper.mapFailureToMessage(TimeoutFailure()));

void main() {
  setUpAll(() {
    EasyLocalization.logger.enableBuildModes = [];
    rateApp = _RateApp();
    di.sl.registerSingleton<Settings>(_Settings());
  });

  tearDownAll(di.sl.reset);

  for (final style in AppStyle.values) {
    for (final multiserver in [false, true]) {
      testWidgets('${style.name}, multiserver $multiserver: only a load that worked can say nothing is playing', (
        tester,
      ) async {
        final activity = _Activity();
        final settingsBloc = _SettingsBloc(_AppSettings(style, multiserver));
        final bloc = ActivityBloc(
          activity: activity,
          imageUrl: _ImageUrl(),
          logging: _Logging(),
          settings: _Settings(),
          settingsBloc: settingsBloc,
        );
        final servers = multiserver ? 2 : 1;

        // Spinners never settle.
        Future<void> settle() async {
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
        }

        Future<void> answer(_Result a, [_Result? b]) {
          activity.answer(a, b ?? a);
          return settle();
        }

        Future<void> refresh({String activeServerId = 'a'}) {
          bloc.add(ActivityFetched(serverList: _servers, multiserver: multiserver, activeServerId: activeServerId));
          return settle();
        }

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<SettingsBloc>.value(value: settingsBloc),
              BlocProvider<AnnouncementsBloc>.value(value: _AnnouncementsBloc()),
              BlocProvider<ActivityBloc>.value(value: bloc),
            ],
            child: style == AppStyle.material
                ? const MaterialApp(home: MaterialStyleActivityView())
                : const CupertinoApp(home: CupertinoStyleActivityView(showBackButton: false)),
          ),
        );
        await settle();
        expect(_nothingPlaying, findsNothing);

        // The first load is still in flight.
        await refresh();
        expect(_nothingPlaying, findsNothing);
        if (!multiserver) expect(find.byType(LinearProgressIndicator), findsNothing);

        await answer(const Right(Tuple2([_stream], true)));
        expect(find.byType(ActivityInfoCardStreamsInfo), findsNWidgets(servers));

        await refresh();
        await answer(Left(TimeoutFailure()));
        expect(_failure, findsNWidgets(servers));
        expect(find.byType(ActivityInfoCardStreamsInfo), findsNothing);

        if (!multiserver) {
          await tester.tap(find.text(LocaleKeys.retry_title));
          await settle();
          expect(_failure, findsOneWidget);
          expect(
            find.byType(style == AppStyle.material ? CircularProgressIndicator : CupertinoActivityIndicator),
            findsOneWidget,
          );
          await answer(const Right(Tuple2([_stream], true)));
          expect(find.byType(ActivityInfoCardStreamsInfo), findsOneWidget);

          await refresh();
          await answer(Left(TimeoutFailure()));
        }

        await refresh();
        expect(_nothingPlaying, findsNothing);
        expect(_failure, findsNWidgets(servers));

        await answer(Left(TimeoutFailure()), const Right(Tuple2([_stream], true)));
        expect(_failure, findsOneWidget);
        expect(find.textContaining('Movie'), findsNWidgets(servers - 1));

        // Switching the active server and back starts over, unless every server is shown.
        await refresh(activeServerId: 'b');
        expect(find.textContaining('Movie'), findsNWidgets(servers - 1));
        await refresh();
        expect(_failure, multiserver ? findsOneWidget : findsNothing);
        expect(_nothingPlaying, findsNothing);

        await answer(const Right(Tuple2([], true)));
        expect(_nothingPlaying, findsNWidgets(servers));
        expect(_failure, findsNothing);

        await tester.pumpWidget(const SizedBox());
        unawaited(bloc.close());
        await tester.pump();
      });
    }
  }
}
