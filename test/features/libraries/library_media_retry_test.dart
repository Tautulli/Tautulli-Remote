import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tautulli_remote/core/database/data/models/server_model.dart';
import 'package:tautulli_remote/core/error/failure.dart';
import 'package:tautulli_remote/core/types/section_type.dart';
import 'package:tautulli_remote/features/image_url/domain/usecases/image_url.dart';
import 'package:tautulli_remote/features/libraries/data/models/library_media_info_model.dart';
import 'package:tautulli_remote/features/libraries/data/models/library_table_model.dart';
import 'package:tautulli_remote/features/libraries/domain/usecases/libraries.dart';
import 'package:tautulli_remote/features/libraries/presentation/bloc/library_media_bloc.dart';
import 'package:tautulli_remote/features/libraries/presentation/widgets/cupertino/cupertino_style_library_details_media_tab.dart';
import 'package:tautulli_remote/features/libraries/presentation/widgets/material/material_style_library_details_media_tab.dart';
import 'package:tautulli_remote/features/logging/domain/usecases/logging.dart';
import 'package:tautulli_remote/features/settings/data/models/app_settings_model.dart';
import 'package:tautulli_remote/features/settings/presentation/bloc/settings_bloc.dart';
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

typedef _Result = Either<Failure, Tuple2<List<LibraryMediaInfoModel>, bool>>;

class _Libraries extends Fake implements Libraries {
  /// Whether each request asked Tautulli for a full refresh.
  final fullRefreshes = <bool?>[];
  Completer<_Result> _pending = Completer();

  void answer(_Result result) {
    _pending.complete(result);
    _pending = Completer();
  }

  @override
  Future<_Result> getLibraryMediaInfo({
    required String tautulliId,
    required int sectionId,
    int? ratingKey,
    SectionType? sectionType,
    String? orderColumn,
    String? orderDir,
    int? start,
    int? length,
    String? search,
    bool? refresh,
  }) {
    fullRefreshes.add(refresh);
    return _pending.future;
  }
}

class _ImageUrl extends Fake implements ImageUrl {}

class _Logging extends Fake implements Logging {
  @override
  void error(String text) {}

  @override
  void info(String text) {}
}

class _AppSettings extends Fake implements AppSettingsModel {
  @override
  ServerModel get activeServer => _server;

  @override
  bool get libraryMediaFullRefresh => true;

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
  setUp(libraryMediaInfoCache.clear);

  for (final material in [true, false]) {
    testWidgets('${material ? 'Material' : 'Cupertino'} Retry asks for the list without a full refresh', (
      tester,
    ) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('PonnamKarthik/fluttertoast'),
        (_) async => true,
      );
      final libraries = _Libraries();
      final settingsBloc = _SettingsBloc();
      final bloc = LibraryMediaBloc(
        libraries: libraries,
        imageUrl: _ImageUrl(),
        logging: _Logging(),
        settingsBloc: settingsBloc,
      );
      const library = LibraryTableModel(sectionId: 1);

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
              ? const MaterialApp(
                  home: Scaffold(
                    body: MaterialStyleLibraryDetailsMediaTab(server: _server, libraryTableModel: library),
                  ),
                )
              : const CupertinoApp(
                  home: CupertinoStyleLibraryDetailsMediaTab(server: _server, libraryTableModel: library),
                ),
        ),
      );
      bloc.add(LibraryMediaFetched(server: _server, sectionId: 1, refresh: false, fullRefresh: false));
      await settle();
      libraries.answer(const Right(Tuple2([LibraryMediaInfoModel(title: 'Dune')], true)));
      await settle();
      expect(find.text('Dune'), findsOneWidget);

      bloc.add(LibraryMediaFetched(server: _server, sectionId: 1, refresh: true, fullRefresh: true));
      await settle();
      libraries.answer(Left(TimeoutFailure()));
      await settle();

      await tester.tap(find.text(LocaleKeys.retry_title));
      await settle();
      expect(libraries.fullRefreshes, [false, true, false]);
      expect(find.text('Dune'), findsNothing);
      expect(find.byType(material ? CircularProgressIndicator : CupertinoActivityIndicator), findsOneWidget);

      libraries.answer(const Right(Tuple2([LibraryMediaInfoModel(title: 'Dune')], true)));
      await settle();
      expect(find.text('Dune'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      unawaited(bloc.close());
      await tester.pump();
    });
  }
}
