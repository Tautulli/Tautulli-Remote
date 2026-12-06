import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// A column of keyed [children] that are reordered with a long press.
class ReorderableTileList extends StatelessWidget {
  final List<Widget> children;
  final ReorderItemProxyDecorator proxyDecorator;

  /// Called with the index to insert at after removing the child at the old index.
  final ReorderCallback onReorder;

  const ReorderableTileList({
    super.key,
    required this.children,
    required this.proxyDecorator,
    required this.onReorder,
  });

  @override
  Widget build(BuildContext context) {
    return ReorderableList(
      primary: false,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: children.length,
      itemBuilder: (context, index) => ReorderableDelayedDragStartListener(
        key: children[index].key,
        index: index,
        child: children[index],
      ),
      proxyDecorator: proxyDecorator,
      onReorderStart: (_) => HapticFeedback.selectionClick(),
      onReorderItem: onReorder,
    );
  }
}
