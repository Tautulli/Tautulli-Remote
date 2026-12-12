import 'package:flutter/widgets.dart';

/// Keeps showing its previous child while hidden behind another route or tab, so updates don't rebuild the subtree
/// until it is shown again.
class FreezeWhenHidden extends StatefulWidget {
  final Widget child;

  const FreezeWhenHidden({
    super.key,
    required this.child,
  });

  @override
  State<FreezeWhenHidden> createState() => _FreezeWhenHiddenState();
}

class _FreezeWhenHiddenState extends State<FreezeWhenHidden> {
  late Widget _child = widget.child;

  @override
  Widget build(BuildContext context) {
    if (TickerMode.valuesOf(context).enabled) _child = widget.child;
    return _child;
  }
}
