import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tautulli_remote/features/wizard/presentation/bloc/wizard_bloc.dart';
import 'package:tautulli_remote/features/wizard/presentation/widgets/cupertino/cupertino_style_wizard_notifications.dart';
import 'package:tautulli_remote/features/wizard/presentation/widgets/material/material_style_wizard_notifications.dart';

const _permissions = MethodChannel('flutter.baseflow.com/permissions/methods');

void main() {
  setUpAll(() => EasyLocalization.logger.enableBuildModes = []);

  // The wizard closes, taking its bloc with it, while the system permission prompt is still open.
  Future<void> check(WidgetTester tester, Widget Function(Widget child) app, Widget step, Type toggle) async {
    final prompt = Completer<Map<int, int>>();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_permissions, (_) => prompt.future);
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_permissions, null));

    await tester.pumpWidget(app(BlocProvider(create: (_) => WizardBloc(), child: step)));
    await tester.tap(find.byType(toggle));
    await tester.pump();

    await tester.pumpWidget(app(const SizedBox()));
    prompt.complete({17: 1}); // Permission.notification granted.
    await tester.pump();

    expect(tester.takeException(), isNull);
  }

  testWidgets('Cupertino notifications step survives the wizard closing under the prompt', (tester) async {
    await check(
      tester,
      (child) => CupertinoApp(home: CupertinoPageScaffold(child: child)),
      const CupertinoStyleWizardNotifications(),
      CupertinoSwitch,
    );
  });

  testWidgets('Material notifications step survives the wizard closing under the prompt', (tester) async {
    await check(
      tester,
      (child) => MaterialApp(
        home: Scaffold(body: Column(children: [child])),
      ),
      const MaterialStyleWizardNotifications(),
      Switch,
    );
  });
}
