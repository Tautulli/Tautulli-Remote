import 'package:flutter/widgets.dart';
import 'package:gap/gap.dart';

import 'details_item_column.dart';

class DetailsItemRow extends StatelessWidget {
  final String title;
  final Widget item;
  final Color titleColor;

  static const titleStyle = TextStyle(fontWeight: FontWeight.w300);

  const DetailsItemRow({
    super.key,
    required this.title,
    required this.item,
    required this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          SizedBox(
            width: DetailsItemColumn.titleWidthOf(context),
            child: Text(
              title,
              style: titleStyle.copyWith(color: titleColor),
              textAlign: TextAlign.end,
            ),
          ),
          const Gap(8),
          Expanded(child: item),
        ],
      ),
    );
  }
}
