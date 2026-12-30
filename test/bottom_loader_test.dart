import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tautulli_remote/core/error/failure.dart';
import 'package:tautulli_remote/core/types/bloc_status.dart';
import 'package:tautulli_remote/core/widgets/cupertino/cupertino_style_bottom_loader.dart';
import 'package:tautulli_remote/core/widgets/material/material_style_bottom_loader.dart';
import 'package:tautulli_remote/translations/locale_keys.g.dart';

void main() {
  setUpAll(() => EasyLocalization.logger.enableBuildModes = []);

  for (final material in [true, false]) {
    testWidgets('${material ? 'Material' : 'Cupertino'} error row fits large text and can be tapped', (tester) async {
      int taps = 0;
      Widget largeText(BuildContext context, Widget? child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2)),
        child: child!,
      );
      final list = ListView(
        children: [
          material
              ? MaterialStyleBottomLoader(
                  status: BlocStatus.failure,
                  failure: TimeoutFailure(),
                  onTap: () => taps++,
                )
              : CupertinoStyleBottomLoader(
                  status: BlocStatus.failure,
                  failure: TimeoutFailure(),
                  onTap: () => taps++,
                ),
        ],
      );

      // Text that doesn't fit fails the test.
      await tester.pumpWidget(
        material
            ? MaterialApp(
                builder: largeText,
                home: Scaffold(body: list),
              )
            : CupertinoApp(builder: largeText, home: list),
      );
      await tester.tap(find.text(LocaleKeys.error_message_timeout));
      expect(taps, 1);
    });
  }
}
