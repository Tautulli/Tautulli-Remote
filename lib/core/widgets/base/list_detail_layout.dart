import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../device_layout/device_layout.dart';
import '../../device_layout/vertical_bar_actions.dart';

const double _kSplitMinWidth = 600;
const double _kSplitMinHeight = 500;

/// Windows narrower than this, taller than wide and without a fold stack details above the list instead of side by side.
const double _kStackedMaxWidth = 700;
const double _kListMinWidth = 320;
const double _kListMaxWidth = 420;
const double _kListFraction = 0.4;

/// True when the window shows a list together with its details: 600dp and wider and 500dp and taller, or any window
/// split by a vertical fold (book pose) or a horizontal fold (table pose). Narrower or shorter windows show the list
/// alone (for example the closed iPhone Duo outer display in landscape, 678x466).
///
/// [ListDetailLayout] arranges the two as follows:
/// - A horizontal fold stacks details above the fold and the list below it.
/// - A vertical fold, or a window of 700dp and wider (or wider than tall), puts them side by side.
/// - A fold-less window from 600dp to under 700dp wide and taller than wide (a dual-screen phone fully open and
///   upright) stacks them with details on the top half and the list on the bottom half.
bool useListDetail(BuildContext context) {
  return _shouldSplit(MediaQuery.sizeOf(context), DeviceLayout.separatingFold(context));
}

/// The split decision for an area of [size]; [ListDetailLayout] passes its own constraints rather than the window.
bool _shouldSplit(Size size, FoldInfo? fold) {
  if (size.width >= _kSplitMinWidth && size.height >= _kSplitMinHeight) return true;
  return fold != null;
}

/// Controls the detail pane of the nearest [ListDetailLayout].
abstract class ListDetailController {
  /// Replaces everything in the detail pane with a single page built by [builder].
  void show(WidgetBuilder builder, {Object? selectionKey});

  /// Returns the detail pane to its placeholder.
  void clear();
}

/// Opens a detail page: in the detail pane when the surrounding [ListDetailLayout] is split, otherwise by pushing
/// [fallbackRoute] on the closest navigator. [selectionKey] identifies the item for [ListDetailLayout.isSelected].
Future<void> openDetail(
  BuildContext context, {
  required WidgetBuilder builder,
  required Route<void> Function(WidgetBuilder builder) fallbackRoute,
  Object? selectionKey,
}) {
  final scope = context.getInheritedWidgetOfExactType<_ListDetailScope>();
  if (scope != null && scope.split) {
    scope.controller.show(builder, selectionKey: selectionKey);
    return Future.value();
  }

  return Navigator.of(context).push(fallbackRoute(builder));
}

/// Closes the page: pops it, or when it is the root of the detail pane returns the pane to its placeholder.
void closeDetail(BuildContext context) {
  final navigator = Navigator.of(context);
  if (navigator.canPop()) {
    navigator.pop();
    return;
  }

  context.getInheritedWidgetOfExactType<_ListDetailScope>()?.controller.clear();
}

class _ListDetailScope extends InheritedWidget {
  final ListDetailController controller;
  final bool split;
  final Object? selection;

  const _ListDetailScope({
    required this.controller,
    required this.split,
    required this.selection,
    required super.child,
  });

  @override
  bool updateShouldNotify(_ListDetailScope oldWidget) {
    return split != oldWidget.split || controller != oldWidget.controller || selection != oldWidget.selection;
  }
}

/// Shows [list] alone on narrow windows (see [useListDetail]). Otherwise it shows [list] and a detail pane with its own
/// [Navigator]: side by side on wide windows and around a vertical fold, stacked (details on top) around a horizontal
/// fold, and stacked at the middle of the height on a fold-less window under 700dp wide that is taller than wide.
class ListDetailLayout extends StatefulWidget {
  final Widget list;
  final WidgetBuilder placeholderBuilder;
  final Color dividerColor;

  /// Creates the style specific page route (for example a `CupertinoPageRoute`) used inside the detail pane.
  final Route<void> Function(WidgetBuilder builder) routeBuilder;

  const ListDetailLayout({
    super.key,
    required this.list,
    required this.placeholderBuilder,
    required this.dividerColor,
    required this.routeBuilder,
  });

  /// Whether the item identified by [key] is open in the detail pane. Only true while split, and rebuilds the caller
  /// when the selection changes.
  static bool isSelected(BuildContext context, Object key) {
    final scope = context.dependOnInheritedWidgetOfExactType<_ListDetailScope>();
    return scope != null && scope.split && scope.selection == key;
  }

  @override
  State<ListDetailLayout> createState() => _ListDetailLayoutState();
}

class _ListDetailLayoutState extends State<ListDetailLayout> implements ListDetailController {
  final GlobalKey _listKey = GlobalKey();
  final GlobalKey _detailKey = GlobalKey();
  Offset _globalOffset = Offset.zero;
  GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final VerticalBarActionsController _detachedBarActions = VerticalBarActionsController(detached: true);

  WidgetBuilder? _detailBuilder;
  Object? _selection;

  @override
  void dispose() {
    _detachedBarActions.dispose();
    super.dispose();
  }

  @override
  void show(WidgetBuilder builder, {Object? selectionKey}) {
    setState(() {
      _detailBuilder = builder;
      _selection = selectionKey;
      _navigatorKey = GlobalKey<NavigatorState>();
    });
  }

  @override
  void clear() {
    setState(() {
      _detailBuilder = null;
      _selection = null;
      _navigatorKey = GlobalKey<NavigatorState>();
    });
  }

  MediaQueryData _paneData(MediaQueryData data, Size size, {required bool isList, bool stacked = false}) {
    if (stacked) {
      // Details sit above the fold and keep the top inset; the list sits below and keeps the bottom inset.
      return data.copyWith(
        size: size,
        padding: isList ? data.padding.copyWith(top: 0) : data.padding.copyWith(bottom: 0),
        viewPadding: isList ? data.viewPadding.copyWith(top: 0) : data.viewPadding.copyWith(bottom: 0),
        displayFeatures: const [],
      );
    }

    return data.copyWith(
      size: size,
      padding: isList ? data.padding.copyWith(right: 0) : data.padding.copyWith(left: 0),
      viewPadding: isList ? data.viewPadding.copyWith(right: 0) : data.viewPadding.copyWith(left: 0),
      displayFeatures: const [],
    );
  }

  /// Measures where the layout sits in the window after layout, because a rail, bar or inset may precede it. The first
  /// frame assumes it starts at the window origin.
  void _measureOffset() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = context.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) return;
      final offset = box.localToGlobal(Offset.zero);
      if ((offset.dx - _globalOffset.dx).abs() > 0.5 || (offset.dy - _globalOffset.dy).abs() > 0.5) {
        setState(() => _globalOffset = offset);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Keeps the list's state when the window switches between narrow and split.
    final list = KeyedSubtree(key: _listKey, child: widget.list);
    final data = MediaQuery.of(context);
    final fold = DeviceLayout.separatingFold(context);

    // Sizing follows the layout's own constraints, not the window: a rail or inset may take part of the window.
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(
          constraints.maxWidth.isFinite ? constraints.maxWidth : data.size.width,
          constraints.maxHeight.isFinite ? constraints.maxHeight : data.size.height,
        );

        if (!_shouldSplit(size, fold)) return list;

        return _buildSplit(data, size, fold, list);
      },
    );
  }

  Widget _buildSplit(MediaQueryData data, Size size, FoldInfo? fold, Widget list) {
    final verticalFold = fold != null && fold.axis == Axis.vertical ? fold.bounds : null;
    final horizontalFold = fold != null && fold.axis == Axis.horizontal ? fold.bounds : null;

    if (fold != null) _measureOffset();

    final double totalWidth = size.width;
    final double height = size.height;

    final double listWidth;
    final double gapWidth;
    if (verticalFold != null) {
      // The fold is in window coordinates; the layout may start right of the window's left edge.
      listWidth = (verticalFold.left - _globalOffset.dx).clamp(0.0, totalWidth);
      gapWidth = math.max(1.0, verticalFold.width).clamp(0.0, totalWidth - listWidth);
    } else {
      listWidth = (totalWidth * _kListFraction).clamp(_kListMinWidth, _kListMaxWidth).clamp(0.0, totalWidth);
      gapWidth = math.min(1.0, totalWidth - listWidth);
    }
    final double detailWidth = math.max(0.0, totalWidth - listWidth - gapWidth);

    // The detail pane's Navigator routes use a ModalBarrier, which wraps in BlockSemantics and drops every earlier
    // painted node in the same semantics container, which would hide the list. Each pane gets its own container so the
    // blocking stays inside the detail pane. The Semantics sits outside the keyed subtrees in every layout.
    Widget listPane(MediaQueryData paneData) {
      return Semantics(
        container: true,
        explicitChildNodes: true,
        child: MediaQuery(data: paneData, child: list),
      );
    }

    Widget detailPane(MediaQueryData paneData) {
      return Semantics(
        container: true,
        explicitChildNodes: true,
        child: KeyedSubtree(
          key: _detailKey,
          child: MediaQuery(
            data: paneData,
            // Lists inside the pane (such as a user's history) must push inside the pane, not replace it.
            child: _ListDetailScope(
              controller: this,
              split: false,
              selection: null,
              child: ClipRect(
                // The pane never publishes its back action to the app's vertical rail.
                child: VerticalBarActionsScope(
                  controller: _detachedBarActions,
                  // The outer navigator's hero controller must not attach to a second navigator.
                  child: HeroControllerScope.none(
                    // System back pops the pane's routes first and reaches the enclosing route only when the pane
                    // navigator has nothing left to pop.
                    child: NavigatorPopHandler<Object?>(
                      onPopWithResult: (_) => _navigatorKey.currentState?.maybePop(),
                      child: Navigator(
                        key: _navigatorKey,
                        onGenerateInitialRoutes: (navigator, initialRoute) => [
                          widget.routeBuilder(_detailBuilder ?? widget.placeholderBuilder),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final bool stackedUpright = fold == null && height > totalWidth && totalWidth < _kStackedMaxWidth;

    if (horizontalFold != null || stackedUpright) {
      // Without a fold the split is synthetic: a 1px divider with details on the top half.
      final double gapHeight = horizontalFold == null ? 1.0 : math.max(1.0, horizontalFold.height).clamp(0.0, height);
      final double detailHeight = horizontalFold == null
          ? ((height - gapHeight) / 2).floorToDouble()
          : (horizontalFold.top - _globalOffset.dy).clamp(0.0, height - gapHeight);
      final double listHeight = math.max(0.0, height - detailHeight - gapHeight);

      return _ListDetailScope(
        controller: this,
        split: true,
        selection: _selection,
        child: Column(
          children: [
            SizedBox(
              height: detailHeight,
              width: totalWidth,
              child: detailPane(_paneData(data, Size(totalWidth, detailHeight), isList: false, stacked: true)),
            ),
            SizedBox(
              height: gapHeight,
              child: Center(
                child: SizedBox(height: 1, child: ColoredBox(color: widget.dividerColor)),
              ),
            ),
            SizedBox(
              height: listHeight,
              width: totalWidth,
              child: listPane(_paneData(data, Size(totalWidth, listHeight), isList: true, stacked: true)),
            ),
          ],
        ),
      );
    }

    return _ListDetailScope(
      controller: this,
      split: true,
      selection: _selection,
      child: Row(
        children: [
          SizedBox(
            width: listWidth,
            child: listPane(_paneData(data, Size(listWidth, height), isList: true)),
          ),
          SizedBox(
            width: gapWidth,
            child: Center(
              child: SizedBox(width: 1, child: ColoredBox(color: widget.dividerColor)),
            ),
          ),
          SizedBox(
            width: detailWidth,
            child: detailPane(_paneData(data, Size(detailWidth, height), isList: false)),
          ),
        ],
      ),
    );
  }
}

/// Outlines a card while its item is open in the detail pane. Always builds the same widgets, so a card keeps its
/// state when it is selected or deselected.
class SelectedCardBorder extends StatelessWidget {
  final bool selected;
  final Color color;
  final double radius;
  final Widget child;

  const SelectedCardBorder({
    super.key,
    required this.selected,
    required this.color,
    this.radius = 12,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected ? true : null,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: selected ? Border.all(color: color, width: 2) : null,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: child,
      ),
    );
  }
}
