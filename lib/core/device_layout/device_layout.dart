import 'dart:async';
import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Height reserved at the top of the iOS vertical bar strip, which holds the status bar items and Dynamic Island.
/// Measured at about 160pt on the iPhone Duo simulator; no API reports it.
const double kVerticalBarStatusReserve = 168;

const _channelName = 'com.tautulli.tautulliRemote/device_layout';

/// Native layout details that Flutter does not report itself (iPhone Duo hinge and vertical status bar).
enum VerticalBarSide { left, right }

class DeviceLayout extends Equatable {
  final List<Rect> folds;
  final VerticalBarSide? verticalBar;

  const DeviceLayout({this.folds = const [], this.verticalBar});

  static const none = DeviceLayout();

  bool get hasVerticalBar => verticalBar != null;

  factory DeviceLayout.fromEvent(Object? event) {
    if (event is! Map) return DeviceLayout.none;

    final folds = <Rect>[];
    final rawFolds = event['folds'];
    if (rawFolds is List) {
      for (final raw in rawFolds) {
        final rect = _parseRect(raw);
        if (rect != null) folds.add(rect);
      }
    }

    final VerticalBarSide? verticalBar = switch (event['verticalBar']) {
      'left' => VerticalBarSide.left,
      'right' => VerticalBarSide.right,
      _ => null,
    };

    return DeviceLayout(folds: folds, verticalBar: verticalBar);
  }

  static Rect? _parseRect(Object? raw) {
    if (raw is! List || raw.length < 4) return null;
    final values = <double>[];
    for (final value in raw.take(4)) {
      if (value is! num || !value.isFinite) return null;
      values.add(value.toDouble());
    }
    return Rect.fromLTWH(values[0], values[1], values[2], values[3]);
  }

  static DeviceLayout of(BuildContext context) {
    final inherited = context.dependOnInheritedWidgetOfExactType<_DeviceLayoutInherited>();
    return inherited?.layout ?? DeviceLayout.none;
  }

  /// The first fold or hinge that separates the screen, or null. Matches `DisplayFeatureSubScreen.avoidBounds`;
  /// cutouts are ignored. Works on Android (Jetpack WindowManager) and iOS (via [DeviceLayoutScope]).
  static FoldInfo? separatingFold(BuildContext context) {
    for (final feature in MediaQuery.displayFeaturesOf(context)) {
      final isFold = feature.type == DisplayFeatureType.fold || feature.type == DisplayFeatureType.hinge;
      if (!isFold) continue;
      if (feature.bounds.shortestSide > 0 || feature.state == DisplayFeatureState.postureHalfOpened) {
        final bounds = feature.bounds;
        return FoldInfo(
          bounds: bounds,
          axis: bounds.height > bounds.width ? Axis.vertical : Axis.horizontal,
        );
      }
    }
    return null;
  }

  /// Where primary navigation should live. iOS reserves a system vertical bar edge on devices such as the iPhone
  /// Duo, so navigation goes inside it. Android has no such edge, so it follows Material 3 window size classes:
  /// 600dp and wider (medium and expanded) uses a navigation rail, compact keeps the bottom bar or drawer.
  static NavigationPlacement navigationPlacement(BuildContext context) {
    if (kIsWeb) return NavigationPlacement.bottomOrDrawer;

    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return DeviceLayout.of(context).verticalBar != null
            ? NavigationPlacement.verticalBar
            : NavigationPlacement.bottomOrDrawer;
      case TargetPlatform.android:
        return MediaQuery.sizeOf(context).width >= 600 ? NavigationPlacement.rail : NavigationPlacement.bottomOrDrawer;
      default:
        return NavigationPlacement.bottomOrDrawer;
    }
  }

  @override
  List<Object?> get props => [folds, verticalBar];
}

enum NavigationPlacement { bottomOrDrawer, verticalBar, rail }

class FoldInfo extends Equatable {
  final Rect bounds;

  /// [Axis.vertical] when the fold runs top to bottom (book pose), otherwise [Axis.horizontal] (table pose).
  final Axis axis;

  const FoldInfo({required this.bounds, required this.axis});

  @override
  List<Object?> get props => [bounds, axis];
}

class DeviceLayoutScope extends StatefulWidget {
  final Widget child;

  const DeviceLayoutScope({super.key, required this.child});

  @override
  State<DeviceLayoutScope> createState() => _DeviceLayoutScopeState();
}

class _DeviceLayoutScopeState extends State<DeviceLayoutScope> {
  StreamSubscription<dynamic>? _subscription;
  DeviceLayout _layout = DeviceLayout.none;

  @override
  void initState() {
    super.initState();
    if (defaultTargetPlatform == TargetPlatform.iOS && !kIsWeb) {
      _subscription = const EventChannel(_channelName).receiveBroadcastStream().listen(
        _onEvent,
        onError: (Object _) {},
      );
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _onEvent(dynamic event) {
    final layout = DeviceLayout.fromEvent(event);
    if (layout == _layout || !mounted) return;

    setState(() => _layout = layout);

    if (kDebugMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        debugPrint(
          'DeviceLayout: $layout padding=${MediaQuery.paddingOf(context)} size=${MediaQuery.sizeOf(context)}',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    // Always inserted, so the tree keeps its shape (and focus and keyboard state) when a fold appears or disappears.
    final Widget child = MediaQuery(
      data: _layout.folds.isEmpty
          ? mediaQuery
          : mediaQuery.copyWith(
              displayFeatures: [
                ...mediaQuery.displayFeatures,
                ..._layout.folds.map(
                  (rect) => DisplayFeature(
                    bounds: rect,
                    // The iPhone Duo crease is gapless, like the Pixel Fold and Galaxy Z Fold, so it is a fold.
                    type: DisplayFeatureType.fold,
                    state: DisplayFeatureState.postureHalfOpened,
                  ),
                ),
              ],
            ),
      child: widget.child,
    );

    return _DeviceLayoutInherited(layout: _layout, child: child);
  }
}

class _DeviceLayoutInherited extends InheritedWidget {
  final DeviceLayout layout;

  const _DeviceLayoutInherited({required this.layout, required super.child});

  @override
  bool updateShouldNotify(_DeviceLayoutInherited oldWidget) => layout != oldWidget.layout;
}
