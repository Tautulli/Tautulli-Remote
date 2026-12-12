import 'package:cupertino_ui/cupertino_ui.dart';

import '../../device_layout/device_layout.dart';
import '../../device_layout/fold_anchor.dart';

/// [showCupertinoModalPopup] that opens on the side of a separating fold that [context] is on.
///
/// `CupertinoModalPopupRoute` already wraps its page in `DisplayFeatureSubScreen`, which keeps the whole popup,
/// including its barrier-sized content area, inside one sub-screen. This only chooses the sub-screen. Without a fold
/// the call is identical to [showCupertinoModalPopup].
Future<T?> showCupertinoStylePopup<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  return showCupertinoModalPopup<T>(
    context: context,
    builder: builder,
    barrierDismissible: barrierDismissible,
    anchorPoint: foldAnchorPoint(context),
  );
}

/// A [CupertinoSheetRoute] whose card stays inside one sub-screen of a separating fold.
///
/// `CupertinoSheetRoute` never uses `DisplayFeatureSubScreen`, so without this a sheet spans the crease. Wrapping
/// `buildContent` keeps the sheet's own look, drag handle and drag to dismiss, because the sheet is laid out inside
/// the sub-screen. The slide in transition and the scaling of the page underneath still use the whole screen.
class _FoldAwareCupertinoSheetRoute<T> extends CupertinoSheetRoute<T> {
  final Offset? anchorPoint;

  _FoldAwareCupertinoSheetRoute({
    required super.scrollableBuilder,
    required super.enableDrag,
    required this.anchorPoint,
  });

  @override
  Widget buildContent(BuildContext context) {
    if (DeviceLayout.separatingFold(context) == null) return super.buildContent(context);

    // The Builder gives the sheet the sub-screen's MediaQuery instead of the full screen one.
    return DisplayFeatureSubScreen(
      anchorPoint: anchorPoint,
      child: Builder(builder: (context) => super.buildContent(context)),
    );
  }
}

/// [showCupertinoSheet] with nested navigation that opens inside the side of a separating fold that [context] is on.
///
/// Without a separating fold when it is called, this is exactly [showCupertinoSheet].
Future<T?> showCupertinoStyleSheet<T>({
  required BuildContext context,
  required ScrollableWidgetBuilder scrollableBuilder,
  bool enableDrag = true,
}) {
  final rootContext = Navigator.of(context, rootNavigator: true).context;
  if (DeviceLayout.separatingFold(rootContext) == null) {
    return showCupertinoSheet<T>(
      context: context,
      useNestedNavigation: true,
      enableDrag: enableDrag,
      scrollableBuilder: scrollableBuilder,
    );
  }

  // Mirrors the nested navigation branch of showCupertinoSheet.
  final nestedNavigatorKey = GlobalKey<NavigatorState>();

  Widget nestedNavigationContent(WidgetBuilder builder) {
    return NavigatorPopHandler(
      onPopWithResult: (T? result) {
        nestedNavigatorKey.currentState!.maybePop();
      },
      child: Navigator(
        key: nestedNavigatorKey,
        initialRoute: '/',
        onGenerateInitialRoutes: (NavigatorState navigator, String initialRouteName) {
          return <Route<void>>[
            CupertinoPageRoute<void>(
              builder: (BuildContext context) {
                return PopScope(
                  canPop: false,
                  onPopInvokedWithResult: (bool didPop, Object? result) {
                    if (didPop) return;
                    Navigator.of(context, rootNavigator: true).pop(result);
                  },
                  child: builder(context),
                );
              },
            ),
          ];
        },
      ),
    );
  }

  return Navigator.of(context, rootNavigator: true).push<T>(
    _FoldAwareCupertinoSheetRoute<T>(
      scrollableBuilder: (context, controller) =>
          nestedNavigationContent((context) => scrollableBuilder(context, controller)),
      enableDrag: enableDrag,
      anchorPoint: foldAnchorPoint(context),
    ),
  );
}
