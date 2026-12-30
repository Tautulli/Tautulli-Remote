import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tautulli_remote/core/database/data/models/server_model.dart';
import 'package:tautulli_remote/core/error/failure.dart';
import 'package:tautulli_remote/core/widgets/cupertino/cupertino_style_user_filter_tile.dart';
import 'package:tautulli_remote/core/widgets/material/material_style_user_filter_tile.dart';
import 'package:tautulli_remote/features/logging/domain/usecases/logging.dart';
import 'package:tautulli_remote/features/settings/data/models/app_settings_model.dart';
import 'package:tautulli_remote/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:tautulli_remote/features/users/data/models/user_model.dart';
import 'package:tautulli_remote/features/users/domain/usecases/users.dart';
import 'package:tautulli_remote/features/users/presentation/bloc/users_bloc.dart';
import 'package:tautulli_remote/translations/locale_keys.g.dart';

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

typedef _Result = Either<Failure, Tuple2<List<UserModel>, bool>>;

class _Users extends Fake implements Users {
  final asked = <String>[];
  Completer<_Result> _pending = Completer();

  void answer(_Result result) {
    _pending.complete(result);
    _pending = Completer();
  }

  @override
  Future<_Result> getUserNames({required String tautulliId}) {
    asked.add(tautulliId);
    return _pending.future;
  }
}

class _Logging extends Fake implements Logging {
  @override
  void error(String text) {}
}

class _AppSettings extends Fake implements AppSettingsModel {
  @override
  ServerModel get activeServer => _server;

  @override
  bool get maskSensitiveInfo => false;
}

class _SettingsBloc extends Fake implements SettingsBloc {
  @override
  final SettingsState state = SettingsSuccess(serverList: const [_server], appSettings: _AppSettings());

  @override
  Stream<SettingsState> get stream => const Stream.empty();

  @override
  void add(SettingsEvent event) {}
}

void main() {
  setUpAll(() => EasyLocalization.logger.enableBuildModes = []);
  setUp(usersCache.clear);

  for (final material in [true, false]) {
    testWidgets('${material ? 'Material' : 'Cupertino'}: a tap after a failed load tries again', (tester) async {
      final users = _Users();
      final settingsBloc = _SettingsBloc();
      final bloc = UsersBloc(users: users, logging: _Logging(), settingsBloc: settingsBloc);
      int opened = 0;

      // Spinners never settle.
      Future<void> settle() async {
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<SettingsBloc>.value(value: settingsBloc),
            BlocProvider.value(value: bloc),
          ],
          child: material
              ? MaterialApp(
                  home: Scaffold(body: MaterialStyleUserFilterTile(userId: -1, onOpen: () => opened++)),
                )
              : CupertinoApp(home: CupertinoStyleUserFilterTile(userId: -1, onOpen: () => opened++)),
        ),
      );
      final spinner = find.byType(material ? CircularProgressIndicator : CupertinoActivityIndicator);
      final issue = find.text(LocaleKeys.failed_users_fetch_message);

      bloc.add(const UsersFetched(server: _server));
      await settle();
      users.answer(Left(TimeoutFailure()));
      await settle();
      expect(issue, findsNothing);

      // Still failing: say so.
      await tester.tap(find.text(LocaleKeys.all_users_title));
      await settle();
      expect(users.asked, ['home', 'home']);
      expect(spinner, findsOneWidget);
      expect(issue, findsNothing);
      users.answer(Left(TimeoutFailure()));
      await settle();
      expect(spinner, findsNothing);
      expect(issue, findsOneWidget);
      expect(opened, 0);
      Navigator.of(tester.element(issue)).pop();
      await settle();

      // Works again: open the list.
      await tester.tap(find.text(LocaleKeys.all_users_title));
      await settle();
      final names = [const UserModel(userId: 1, friendlyName: 'Alex')];
      users.answer(Right(Tuple2(names, true)));
      await settle();
      expect(opened, 1);
      expect(spinner, findsNothing);
      expect(issue, findsNothing);

      await tester.pumpWidget(const SizedBox());
      unawaited(bloc.close());
      await tester.pump();
    });
  }
}
