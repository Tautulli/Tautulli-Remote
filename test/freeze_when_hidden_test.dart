import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/widgets/base/freeze_when_hidden.dart';

PageRouteBuilder<void> _route(Widget page) => PageRouteBuilder(
  transitionDuration: Duration.zero,
  reverseTransitionDuration: Duration.zero,
  pageBuilder: (_, _, _) => page,
);

void main() {
  testWidgets('skips rebuilds while under another route and shows the latest child once uncovered', (tester) async {
    final value = ValueNotifier(0);
    final navigator = GlobalKey<NavigatorState>();
    var builds = 0;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Navigator(
          key: navigator,
          onGenerateRoute: (_) => _route(
            ValueListenableBuilder<int>(
              valueListenable: value,
              builder: (_, current, _) => FreezeWhenHidden(
                child: Builder(
                  builder: (_) {
                    builds++;
                    return Text('$current');
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
    value.value = 1;
    await tester.pump();
    expect(builds, 2);

    navigator.currentState!.push(_route(const SizedBox()));
    await tester.pumpAndSettle();
    value.value = 2;
    await tester.pump();
    expect(builds, 2);

    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(builds, 3);
    expect(find.text('2'), findsOneWidget);
  });
}
