// The raw event maps stand in for platform channel messages, which are never const.
// ignore_for_file: prefer_const_literals_to_create_immutables

import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/device_layout/device_layout.dart';

const _channel = EventChannel('com.tautulli.tautulliRemote/device_layout');

Future<T> _readFromContext<T>(
  WidgetTester tester,
  T Function(BuildContext context) read, {
  Size size = const Size(800, 600),
  List<DisplayFeature> features = const [],
  Widget Function(Widget child)? wrap,
}) async {
  late T result;
  Widget child = Builder(
    builder: (context) {
      result = read(context);
      return const SizedBox();
    },
  );
  if (wrap != null) child = wrap(child);

  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(size: size, displayFeatures: features),
        child: child,
      ),
    ),
  );
  return result;
}

DisplayFeature _feature(
  Rect bounds, {
  DisplayFeatureType type = DisplayFeatureType.fold,
  DisplayFeatureState state = DisplayFeatureState.postureFlat,
}) => DisplayFeature(bounds: bounds, type: type, state: state);

void _resetPlatform() => debugDefaultTargetPlatformOverride = null;

void main() {
  group('DeviceLayout.fromEvent', () {
    test('parses folds and the vertical bar side', () {
      final layout = DeviceLayout.fromEvent(const {
        'folds': [
          [1, 2, 3, 4],
        ],
        'verticalBar': 'right',
      });

      expect(layout.folds, [const Rect.fromLTWH(1, 2, 3, 4)]);
      expect(layout.verticalBar, VerticalBarSide.right);
      expect(layout.hasVerticalBar, isTrue);
    });

    test('anything else is no fold and no vertical bar', () {
      expect(DeviceLayout.fromEvent(null), DeviceLayout.none);
      expect(
        DeviceLayout.fromEvent({
          'folds': [
            'x',
            [1, 2],
          ],
          'verticalBar': 'top',
        }),
        DeviceLayout.none,
      );
    });
  });

  group('DeviceLayout.separatingFold', () {
    testWidgets('is null without display features', (tester) async {
      expect(await _readFromContext(tester, DeviceLayout.separatingFold), isNull);
    });

    testWidgets('finds a vertical fold with a gap', (tester) async {
      final fold = await _readFromContext(
        tester,
        DeviceLayout.separatingFold,
        features: [_feature(const Rect.fromLTWH(395, 0, 10, 600))],
      );

      expect(fold, const FoldInfo(bounds: Rect.fromLTWH(395, 0, 10, 600), axis: Axis.vertical));
    });

    testWidgets('finds a horizontal hinge', (tester) async {
      final fold = await _readFromContext(
        tester,
        DeviceLayout.separatingFold,
        features: [_feature(const Rect.fromLTWH(0, 295, 800, 10), type: DisplayFeatureType.hinge)],
      );

      expect(fold?.axis, Axis.horizontal);
    });

    testWidgets('accepts a zero width fold only when half opened', (tester) async {
      const bounds = Rect.fromLTWH(400, 0, 0, 600);

      expect(await _readFromContext(tester, DeviceLayout.separatingFold, features: [_feature(bounds)]), isNull);
      expect(
        await _readFromContext(
          tester,
          DeviceLayout.separatingFold,
          features: [_feature(bounds, state: DisplayFeatureState.postureHalfOpened)],
        ),
        const FoldInfo(bounds: bounds, axis: Axis.vertical),
      );
    });

    testWidgets('ignores cutouts', (tester) async {
      final fold = await _readFromContext(
        tester,
        DeviceLayout.separatingFold,
        features: [
          _feature(
            const Rect.fromLTWH(300, 0, 100, 30),
            type: DisplayFeatureType.cutout,
            state: DisplayFeatureState.unknown,
          ),
        ],
      );

      expect(fold, isNull);
    });

    testWidgets('returns the first of several folds', (tester) async {
      final fold = await _readFromContext(
        tester,
        DeviceLayout.separatingFold,
        features: [
          _feature(const Rect.fromLTWH(100, 0, 10, 600)),
          _feature(const Rect.fromLTWH(500, 0, 10, 600)),
        ],
      );

      expect(fold?.bounds.left, 100);
    });
  });

  group('DeviceLayout.navigationPlacement', () {
    testWidgets('Android uses a rail from 600dp wide', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(_resetPlatform);

      expect(
        await _readFromContext(tester, DeviceLayout.navigationPlacement, size: const Size(599, 800)),
        NavigationPlacement.bottomOrDrawer,
      );
      expect(
        await _readFromContext(tester, DeviceLayout.navigationPlacement, size: const Size(600, 800)),
        NavigationPlacement.rail,
      );
    });

    testWidgets('iOS without a vertical bar keeps the bottom bar', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(_resetPlatform);

      expect(
        await _readFromContext(tester, DeviceLayout.navigationPlacement, size: const Size(1000, 800)),
        NavigationPlacement.bottomOrDrawer,
      );
    });

    testWidgets('other platforms use the bottom bar or drawer', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(_resetPlatform);

      expect(
        await _readFromContext(tester, DeviceLayout.navigationPlacement, size: const Size(1000, 800)),
        NavigationPlacement.bottomOrDrawer,
      );
    });

    testWidgets('iOS with a reported vertical bar puts navigation in it', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(_resetPlatform);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockStreamHandler(
        _channel,
        MockStreamHandler.inline(onListen: (arguments, events) => events.success({'verticalBar': 'left'})),
      );
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockStreamHandler(_channel, null),
      );

      NavigationPlacement? placement;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(800, 600)),
            child: DeviceLayoutScope(
              child: Builder(
                builder: (context) {
                  placement = DeviceLayout.navigationPlacement(context);
                  return const SizedBox();
                },
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(placement, NavigationPlacement.verticalBar);
    });
  });
}
