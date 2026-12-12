import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/device_layout/vertical_bar_actions.dart';

void main() {
  group('VerticalBarActionsController', () {
    late VerticalBarActionsController controller;
    late int notifications;

    setUp(() {
      controller = VerticalBarActionsController();
      notifications = 0;
      controller.addListener(() => notifications++);
    });

    tearDown(() => controller.dispose());

    test('starts empty and attached', () {
      expect(controller.onBack, isNull);
      expect(controller.detached, isFalse);
      expect(VerticalBarActionsController(detached: true).detached, isTrue);
    });

    test('publishBack exposes the action and notifies', () {
      void onBack() {}
      final owner = Object();

      controller.publishBack(owner, onBack);

      expect(controller.onBack, same(onBack));
      expect(notifications, 1);
    });

    test('publishing again for the same owner does not notify', () {
      final owner = Object();

      controller.publishBack(owner, () {});
      controller.publishBack(owner, () {});

      expect(notifications, 1);
    });

    test('a new owner replaces the action and notifies', () {
      void second() {}
      controller.publishBack(Object(), () {});

      controller.publishBack(Object(), second);

      expect(controller.onBack, same(second));
      expect(notifications, 2);
    });

    test('clear removes the action for its owner and notifies', () {
      final owner = Object();
      controller.publishBack(owner, () {});

      controller.clear(owner);

      expect(controller.onBack, isNull);
      expect(notifications, 2);
    });

    test('clear from a different owner is ignored', () {
      void onBack() {}
      controller.publishBack(Object(), onBack);

      controller.clear(Object());

      expect(controller.onBack, same(onBack));
      expect(notifications, 1);
    });

    test('clearing an empty controller does not notify', () {
      controller.clear(Object());

      expect(notifications, 0);
    });
  });

  testWidgets('notification caused during build is deferred until after the frame', (tester) async {
    final controller = VerticalBarActionsController();
    addTearDown(controller.dispose);
    final phases = <SchedulerPhase>[];
    controller.addListener(() => phases.add(SchedulerBinding.instance.schedulerPhase));

    final owner = Object();
    VoidCallback? seenByRail;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: VerticalBarActionsScope(
          controller: controller,
          child: Builder(
            builder: (context) {
              // The rail rebuilds from this scope, so an immediate notification here would dirty it mid-build.
              seenByRail = VerticalBarActionsScope.watch(context)?.onBack;
              return Builder(
                builder: (context) {
                  VerticalBarActionsScope.maybeOf(context)!.publishBack(owner, () {});
                  return const SizedBox();
                },
              );
            },
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(seenByRail, isNull);
    expect(phases, [SchedulerPhase.postFrameCallbacks]);

    await tester.pump();

    expect(seenByRail, isNotNull);
    expect(controller.onBack, isNotNull);
  });
}
