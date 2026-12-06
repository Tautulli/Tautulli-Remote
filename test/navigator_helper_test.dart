import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/global_keys/global_keys.dart';
import 'package:tautulli_remote/core/helpers/navigator_helper.dart';

void main() {
  testWidgets('navigatorReady waits for the Navigator without scheduling frames', (tester) async {
    bool ready = false;
    await tester.pumpWidget(const SizedBox());
    navigatorReady().then((_) => ready = true);

    await tester.pump();
    await tester.pump();
    expect(ready, isFalse);
    expect(tester.binding.hasScheduledFrame, isFalse);

    await tester.pumpWidget(
      WidgetsApp(
        navigatorKey: navigatorKey,
        color: const Color(0xff000000),
        onGenerateRoute: (_) => PageRouteBuilder(pageBuilder: (_, _, _) => const SizedBox()),
      ),
    );
    await tester.pump();
    expect(ready, isTrue);
  });
}
