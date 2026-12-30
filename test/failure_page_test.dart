import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/src/localization.dart';
import 'package:easy_localization/src/translations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tautulli_remote/core/error/failure.dart';
import 'package:tautulli_remote/core/pages/cupertino/cupertino_style_failure_page.dart';
import 'package:tautulli_remote/core/pages/material/material_style_failure_page.dart';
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
