import 'dart:async';

import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/database/data/models/server_model.dart';
import 'package:tautulli_remote/core/error/failure.dart';
import 'package:tautulli_remote/core/types/media_type.dart';
import 'package:tautulli_remote/features/activity/data/models/activity_model.dart';
import 'package:tautulli_remote/features/activity/presentation/widgets/base/activity_details_page_details.dart';
import 'package:tautulli_remote/features/geo_ip/data/models/geo_ip_model.dart';
import 'package:tautulli_remote/features/geo_ip/domain/usecases/geo_ip.dart';
import 'package:tautulli_remote/features/geo_ip/presentation/bloc/geo_ip_bloc.dart';
import 'package:tautulli_remote/features/history/data/models/history_model.dart';
import 'package:tautulli_remote/features/history/presentation/widgets/base/history_details_page_details.dart';
import 'package:tautulli_remote/features/logging/domain/usecases/logging.dart';
import 'package:tautulli_remote/features/settings/data/models/app_settings_model.dart';
import 'package:tautulli_remote/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:tautulli_remote/translations/locale_keys.g.dart';

const _server = ServerModel(
  id: 1,
  sortIndex: 0,
  plexName: 'Test',
  plexIdentifier: 'plex',
  tautulliId: 'tautulli',
  primaryConnectionAddress: 'http://test',
  primaryConnectionProtocol: 'http',
  primaryConnectionDomain: 'test',
  deviceToken: 'token',
  primaryActive: true,
  pushRegistered: false,
  plexPass: false,
  customHeaders: [],
);

const _first = '203.0.113.1';
const _second = '203.0.113.2';
const _boston = GeoIpModel(city: 'Boston', region: 'Massachusetts', code: 'US');
const _paris = GeoIpModel(city: 'Paris', region: 'Ile-de-France', code: 'FR');

class _Logging extends Fake implements Logging {
  @override
  void error(String text, [_, _]) {}
}

/// Answers a lookup when the test completes it.
class _GeoIp extends Fake implements GeoIp {
  final pending = <String, Completer<Either<Failure, Tuple2<GeoIpModel, bool>>>>{};

  @override
  Future<Either<Failure, Tuple2<GeoIpModel, bool>>> lookup({required String tautulliId, required String ipAddress}) =>
      (pending[ipAddress] = Completer()).future;

  void find(String ipAddress, GeoIpModel location) => pending[ipAddress]!.complete(Right(Tuple2(location, true)));

  void fail(String ipAddress) => pending[ipAddress]!.complete(Left(TimeoutFailure()));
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

final _pages = <String, Widget Function(String ipAddress)>{
  'activity': (ipAddress) => ActivityDetailsPageDetails(
    server: _server,
    activity: ActivityModel(ipAddress: ipAddress, mediaType: MediaType.photo),
    arrowIcon: const SizedBox(),
    iconColor: const Color(0xFFFFFFFF),
    titleColor: const Color(0xFFFFFFFF),
    lockIcon: const SizedBox(),
    loadingIndicator: const Text('loading'),
  ),
  'history': (ipAddress) => HistoryDetailsPageDetails(
    server: _server,
    history: HistoryModel(ipAddress: ipAddress),
    titleColor: const Color(0xFFFFFFFF),
    loadingIndicator: const Text('loading'),
  ),
};

void main() {
  setUpAll(() => EasyLocalization.logger.enableBuildModes = []);

  for (final MapEntry(key: name, value: page) in _pages.entries) {
    group(name, () {
      late _GeoIp geoIp;
      late GeoIpBloc bloc;
      late Key pageKey;

      // Called in each test, because a bloc made in setUp would not run on the test's clock.
      void start() {
        geoIp = _GeoIp();
        bloc = GeoIpBloc(geoIp: geoIp, logging: _Logging(), settingsBloc: _SettingsBloc());
        // Not awaited: closing waits for every lookup, also one that a failed test left open.
        addTearDown(() => unawaited(bloc.close()));
      }

      /// Opens a page for [ipAddress], or changes the address of the open page if [samePage] is set.
      Future<void> open(WidgetTester tester, String ipAddress, {bool samePage = false}) async {
        if (!samePage) pageKey = UniqueKey();
        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<SettingsBloc>.value(value: _SettingsBloc()),
              BlocProvider<GeoIpBloc>.value(value: bloc),
            ],
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: SingleChildScrollView(
                child: KeyedSubtree(key: pageKey, child: page(ipAddress)),
              ),
            ),
          ),
        );
        await tester.pump();
      }

      testWidgets('a failed lookup shows only on its own address', (tester) async {
        start();
        await open(tester, _first);
        geoIp.find(_first, _boston);
        await tester.pumpAndSettle();
        expect(find.text('Boston, Massachusetts US'), findsOneWidget);

        await open(tester, _second);
        geoIp.fail(_second);
        await tester.pumpAndSettle();
        expect(find.text(LocaleKeys.location_lookup_failed_message), findsOneWidget);

        await open(tester, _first);
        expect(find.text('Boston, Massachusetts US'), findsOneWidget);

        await open(tester, '203.0.113.3');
        expect(find.text('loading'), findsOneWidget);
      });

      testWidgets('an address keeps loading until its own lookup is done', (tester) async {
        start();
        await open(tester, _first);
        await open(tester, _second);
        geoIp.find(_first, _boston);
        await tester.pumpAndSettle();
        expect(find.text('loading'), findsOneWidget);

        geoIp.find(_second, _paris);
        await tester.pumpAndSettle();
        expect(find.text('Paris, Ile-de-France FR'), findsOneWidget);
      });

      testWidgets('a failed address is looked up again when it is reopened', (tester) async {
        start();
        await open(tester, _first);
        geoIp.fail(_first);
        await tester.pumpAndSettle();

        await open(tester, _first);
        expect(find.text('loading'), findsOneWidget);

        geoIp.find(_first, _boston);
        await tester.pumpAndSettle();
        expect(find.text('Boston, Massachusetts US'), findsOneWidget);
      });

      testWidgets('only the known parts of a location are shown', (tester) async {
        start();
        for (final (index, (location, text)) in [
          (const GeoIpModel(code: 'US'), 'US'),
          (const GeoIpModel(region: 'Texas', code: 'US'), 'Texas US'),
          (const GeoIpModel(city: 'Boston'), 'Boston'),
          (const GeoIpModel(), LocaleKeys.unknown_title),
        ].indexed) {
          final ipAddress = '203.0.113.${index + 10}';
          await open(tester, ipAddress);
          geoIp.find(ipAddress, location);
          await tester.pumpAndSettle();
          // A photo's bandwidth is unknown too.
          expect(
            find.descendant(of: find.byType(BlocBuilder<GeoIpBloc, GeoIpState>), matching: find.text(text)),
            findsOneWidget,
          );
        }
      });

      testWidgets('a private or missing address has no location', (tester) async {
        start();
        for (final ipAddress in ['192.168.1.10', '']) {
          await open(tester, ipAddress);
          expect(geoIp.pending, isEmpty);
          expect(find.text(LocaleKeys.user_title), findsOneWidget);
          expect(find.text(LocaleKeys.location_title), findsNothing);
        }
      });

      if (name == 'activity') {
        testWidgets('a new address is looked up while the page stays open', (tester) async {
          start();
          await open(tester, '192.168.1.10');
          for (final (ipAddress, location, text) in [
            (_first, _boston, 'Boston, Massachusetts US'),
            (_second, _paris, 'Paris, Ile-de-France FR'),
          ]) {
            await open(tester, ipAddress, samePage: true);
            geoIp.find(ipAddress, location);
            await tester.pumpAndSettle();
            expect(find.text(text), findsOneWidget);
          }
        });
      }
    });
  }
}
