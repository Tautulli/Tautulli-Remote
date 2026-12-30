import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/database/data/models/server_model.dart';
import 'package:tautulli_remote/core/error/failure.dart';
import 'package:tautulli_remote/core/types/bloc_status.dart';
import 'package:tautulli_remote/core/types/media_type.dart';
import 'package:tautulli_remote/dependency_injection.dart' as di;
import 'package:tautulli_remote/features/media/data/models/media_model.dart';
import 'package:tautulli_remote/features/media/presentation/bloc/metadata_bloc.dart';
import 'package:tautulli_remote/features/media/presentation/widgets/base/parent_album_loader.dart';
import 'package:tautulli_remote/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:tautulli_remote/translations/locale_keys.g.dart';

class FakeMetadataBloc extends Cubit<MetadataState> implements MetadataBloc {
  final events = <MetadataFetched>[];

  FakeMetadataBloc() : super(const MetadataState());

  @override
  void add(MetadataEvent event) => events.add(event as MetadataFetched);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeSettingsBloc extends Cubit<SettingsState> implements SettingsBloc {
  FakeSettingsBloc() : super(SettingsInitial());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeServer implements ServerModel {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const album = MediaModel(ratingKey: 2, parentRatingKey: 3, title: 'Summer');
  late FakeMetadataBloc bloc;
  late List<MediaModel> opened;
  late List<String> toasts;

  setUpAll(() => EasyLocalization.logger.enableBuildModes = []);

  setUp(() {
    bloc = FakeMetadataBloc();
    opened = [];
    toasts = [];
    di.sl.registerFactoryParam<MetadataBloc, SettingsBloc, void>((_, _) => bloc);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('PonnamKarthik/fluttertoast'),
      (call) async {
        if (call.method == 'showToast') toasts.add((call.arguments as Map)['msg'] as String);
        return true;
      },
    );
  });

  tearDown(di.sl.reset);

  Future<void> pumpLoader(WidgetTester tester) => tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: BlocProvider<SettingsBloc>(
        create: (_) => FakeSettingsBloc(),
        child: ParentAlbumLoader(
          server: FakeServer(),
          ratingKey: 2,
          onOpen: opened.add,
          builder: (waiting, onTap) => GestureDetector(onTap: onTap, child: Text(waiting ? 'waiting' : 'album')),
        ),
      ),
    ),
  );

  testWidgets('loads the album when built, and a tap while loading opens it once loaded', (tester) async {
    await pumpLoader(tester);
    expect(bloc.events.single.ratingKey, 2);

    await tester.tap(find.text('album'));
    await tester.pump();
    expect(find.text('waiting'), findsOneWidget);
    expect(opened, isEmpty);

    bloc.emit(const MetadataState(status: BlocStatus.success, metadata: album));
    await tester.pump();
    expect(opened.single.ratingKey, 2);
    expect(opened.single.parentRatingKey, 3);
    expect(opened.single.mediaType, MediaType.photoAlbum);
  });

  testWidgets('opens a loaded album at once', (tester) async {
    await pumpLoader(tester);
    bloc.emit(const MetadataState(status: BlocStatus.success, metadata: album));
    await tester.pump();
    expect(opened, isEmpty);

    await tester.tap(find.text('album'));
    await tester.pump();
    expect(opened.single.ratingKey, 2);
  });

  testWidgets('stops waiting on a failure and shows it, and a tap after one fetches again', (tester) async {
    await pumpLoader(tester);
    await tester.tap(find.text('album'));
    await tester.pump();

    bloc.emit(MetadataState(status: BlocStatus.failure, failure: TimeoutFailure()));
    await tester.pump();
    await tester.pump();
    expect(find.text('album'), findsOneWidget);
    expect(opened, isEmpty);
    expect(toasts, [LocaleKeys.error_message_timeout]);

    await tester.tap(find.text('album'));
    await tester.pump();
    expect(bloc.events.last.freshFetch, isTrue);
    expect(find.text('waiting'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });
}
