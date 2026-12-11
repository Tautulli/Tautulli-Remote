import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'details_item_row.dart';

/// Lines up the titles of its [DetailsItemRow] children, at least 90 wide and wide enough for the longest word.
class DetailsItemColumn extends StatelessWidget {
  final List<Widget> children;

  /// Titles shown elsewhere, such as on another tab, that the title column must also fit so the two line up.
  final List<String> alignWith;

  const DetailsItemColumn({
    super.key,
    required this.children,
    this.alignWith = const [],
  });

  /// The title width of the nearest [DetailsItemColumn], or 90 outside one.
  static double titleWidthOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TitleWidth>()?.width ?? 90;

  @override
  Widget build(BuildContext context) {
    TextStyle style = DefaultTextStyle.of(context).style.merge(DetailsItemRow.titleStyle);
    if (MediaQuery.boldTextOf(context)) style = style.merge(const TextStyle(fontWeight: FontWeight.bold));

    double longestWord = 0;
    for (final title in [for (final row in children.whereType<DetailsItemRow>()) row.title, ...alignWith]) {
      final painter = TextPainter(
        text: TextSpan(text: title, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        locale: Localizations.maybeLocaleOf(context),
      )..layout();
      longestWord = math.max(longestWord, painter.minIntrinsicWidth.ceilToDouble());
      painter.dispose();
    }

    return LayoutBuilder(
      builder: (context, constraints) => _TitleWidth(
        width: math.max(90, math.min(longestWord, constraints.maxWidth * 0.4)),
        child: Column(children: children),
      ),
    );
  }
}

class _TitleWidth extends InheritedWidget {
  final double width;

  const _TitleWidth({
    required this.width,
    required super.child,
  });

  @override
  bool updateShouldNotify(_TitleWidth oldWidget) => width != oldWidget.width;
}
