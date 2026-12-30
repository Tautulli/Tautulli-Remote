import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/src/localization.dart';
import 'package:easy_localization/src/translations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tautulli_remote/core/error/failure.dart';
import 'package:tautulli_remote/core/pages/cupertino/cupertino_style_failure_page.dart';
import 'package:tautulli_remote/core/pages/material/material_style_failure_page.dart';
import 'package:tautulli_remote/core/widgets/cupertino/cupertino_style_refresh_page.dart';
import 'package:tautulli_remote/core/widgets/material/material_style_refresh_indicator.dart';
import 'package:tautulli_remote/translations/codegen_loader.g.dart';

void main() {
  setUpAll(() {
    Localization.load(const Locale('en'), translations: Translations(CodegenLoader.mapLocales['en']!));
  });

  for (final material in [true, false]) {
    Widget app(Failure? failure) => material
        ? MaterialApp(
            home: Scaffold(body: MaterialStyleFailurePage(failure: failure)),
          )
        : CupertinoApp(
            home: CupertinoPageScaffold(child: CupertinoStyleFailurePage(failure: failure)),
          );

    testWidgets('${material ? 'Material' : 'Cupertino'} Get Help opens the docs section for the error', (tester) async {
      final opened = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/url_launcher'),
        (call) async {
          if (call.method == 'launch') opened.add(call.arguments['url'] as String);
          return true;
        },
      );

      for (final failure in [ConnectionRefusedFailure(), null]) {
        await tester.pumpWidget(app(failure));
        await tester.tap(find.text('Get Help'));
        await tester.pump();
      }

      expect(opened, [
        'https://docs.tautulliremote.com/go/error/error_message_connection_refused',
        'https://docs.tautulliremote.com/go/error/error_message_generic',
      ]);
    });

    testWidgets('${material ? 'Material' : 'Cupertino'} Retry does the refresh of the page around it', (tester) async {
      int refreshes = 0;
      Future<void> onRefresh() async => refreshes++;

      Future<void> pump(Failure failure, {bool loading = false}) => tester.pumpWidget(
        material
            ? MaterialApp(
                home: Scaffold(
                  body: MaterialStyleRefreshIndicator(
                    onRefresh: onRefresh,
                    child: MaterialStyleFailurePage(failure: failure, loading: loading),
                  ),
                ),
              )
            : CupertinoApp(
                home: CupertinoStyleRefreshPage(
                  onRefresh: onRefresh,
                  sliver: SliverToBoxAdapter(
                    child: SizedBox(
                      height: 400,
                      child: CupertinoStyleFailurePage(failure: failure, loading: loading),
                    ),
                  ),
                ),
              ),
      );
      final retry = find.byType(material ? ElevatedButton : CupertinoButton).first;
      final spinner = find.descendant(
        of: retry,
        matching: find.byType(material ? CircularProgressIndicator : CupertinoActivityIndicator),
      );

      await pump(TimeoutFailure());
      final size = tester.getSize(retry);
      expect(spinner, findsNothing);
      await tester.tap(find.text('Retry'));
      expect(refreshes, 1);

      await pump(TimeoutFailure(), loading: true);
      expect(spinner, findsOneWidget);
      expect(tester.getSize(retry), size);
      if (!material) expect(tester.widget<CupertinoButton>(retry).enabled, isFalse);
      await tester.tap(retry);
      expect(refreshes, 1);

      // Trying again can't help until a server is registered.
      await pump(MissingServerFailure());
      expect(find.text('Retry'), findsNothing);
      expect(find.text('Get Help'), findsOneWidget);
    });

    testWidgets('${material ? 'Material' : 'Cupertino'} Get Help can be reached with large text', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 480);
      tester.platformDispatcher.textScaleFactorTestValue = 3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await tester.pumpWidget(app(ServerUnreachableFailure()));
      expect(find.text('Get Help').hitTestable(), findsNothing);

      await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(find.text('Get Help').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
