import 'package:flutter/widgets.dart';

import 'device_layout.dart';

/// The point that picks which side of a separating fold a popup or sheet opens on: the center of the widget behind
/// [context], so something opened from one pane stays in that pane.
///
/// Null when there is no separating fold, which leaves the framework default untouched. Also null when the widget
/// spans the fold (for example a page that holds both panes), so the framework default side is used instead.
///
/// The fold is looked up from the root navigator's context because the panes of `ListDetailLayout` strip the display
/// features from their own MediaQuery, and popups and sheets are pushed on the root navigator, which still has them.
Offset? foldAnchorPoint(BuildContext context) {
  final rootContext = Navigator.of(context, rootNavigator: true).context;
  final fold = DeviceLayout.separatingFold(rootContext);
  if (fold == null) return null;

  final renderObject = context.findRenderObject();
  if (renderObject is! RenderBox || !renderObject.attached || !renderObject.hasSize) return null;

  final rect = renderObject.localToGlobal(Offset.zero) & renderObject.size;
  final bounds = fold.bounds;
  final bool spansFold = fold.axis == Axis.vertical
      ? rect.left < bounds.left && rect.right > bounds.right
      : rect.top < bounds.top && rect.bottom > bounds.bottom;

  return spansFold ? null : rect.center;
}
