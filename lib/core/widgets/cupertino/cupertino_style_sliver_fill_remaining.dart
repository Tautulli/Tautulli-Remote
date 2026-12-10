import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart';

/// Fills the rest of the viewport down to the bottom padding the scroll view adds for the tab bar, so a status or
/// loading child centers above the bar.
class CupertinoStyleSliverFillRemaining extends StatelessWidget {
  final Widget child;

  const CupertinoStyleSliverFillRemaining({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final double bottomPadding = MediaQuery.paddingOf(context).bottom;

    return SliverLayoutBuilder(
      builder: (context, constraints) => SliverToBoxAdapter(
        child: SizedBox(
          height: max(0, constraints.viewportMainAxisExtent - constraints.precedingScrollExtent - bottomPadding),
          child: child,
        ),
      ),
    );
  }
}
