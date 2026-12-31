import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:firebase_crashlytics_platform_interface/firebase_crashlytics_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/database/data/models/server_model.dart';
import 'package:tautulli_remote/features/logging/domain/usecases/logging.dart';
import 'package:tautulli_remote/features/settings/presentation/bloc/settings_bloc.dart';

const testServer = ServerModel(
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

/// Records each line as `level: text`.
class FakeLogging extends Fake implements Logging {
  final lines = <String>[];

  @override
  void trace(String text) => lines.add('trace: $text');

  @override
  void debug(String text) => lines.add('debug: $text');

  @override
  void info(String text) => lines.add('info: $text');

  @override
  void warning(String text) => lines.add('warning: $text');

  @override
  void error(String text) => lines.add('error: $text');

  @override
  void severe(String text) => lines.add('severe: $text');

  @override
  void fatal(String text) => lines.add('fatal: $text');
}

/// Records events and stays in one state. Reading the state fails if none was given.
class FakeSettingsBloc extends Fake implements SettingsBloc {
  FakeSettingsBloc([this._state]);

  final SettingsState? _state;
  final events = <SettingsEvent>[];

  @override
  SettingsState get state => _state!;

  @override
  Stream<SettingsState> get stream => const Stream.empty();

  @override
  void add(SettingsEvent event) => events.add(event);
}

/// Records each report as `fatal: error` or `non-fatal: error`.
class FakeCrashlytics extends FirebaseCrashlyticsPlatform {
  FakeCrashlytics._() : super(appInstance: Firebase.app());

  final reports = <String>[];

  /// Call this in `setUpAll`.
  static Future<FakeCrashlytics> install() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestFirebaseCoreHostApi.setUp(_FirebaseApp());
    await Firebase.initializeApp();
    final crashlytics = FakeCrashlytics._();
    FirebaseCrashlyticsPlatform.instance = crashlytics;
    return crashlytics;
  }

  @override
  FirebaseCrashlyticsPlatform setInitialValues({required bool isCrashlyticsCollectionEnabled}) => this;

  @override
  Future<void> recordError({
    required String exception,
    required String information,
    required String? reason,
    bool fatal = false,
    String? buildId,
    List<String> loadingUnits = const [],
    List<Map<String, String>>? stackTraceElements,
  }) async => reports.add('${fatal ? 'fatal' : 'non-fatal'}: $exception');
}

class _FirebaseApp extends MockFirebaseApp {
  @override
  Future<List<CoreInitializeResponse>> initializeCore() async => [
    for (final app in await super.initializeCore())
      CoreInitializeResponse(
        name: app.name,
        options: app.options,
        pluginConstants: {
          'plugins.flutter.io/firebase_crashlytics': {'isCrashlyticsCollectionEnabled': true},
        },
      ),
  ];
}
