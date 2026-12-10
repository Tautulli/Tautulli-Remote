import 'package:flutter/widgets.dart';

import '../../../../../core/types/media_type.dart';
import '../../../data/models/history_model.dart';

class HistoryDetailsTitleRow extends StatelessWidget {
  final HistoryModel history;
  final double fontSize;
  final int? maxLines;

  const HistoryDetailsTitleRow({
    super.key,
    required this.history,
    required this.fontSize,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    int? lines;
    String text;

    switch (history.mediaType) {
      case (MediaType.episode):
        lines = 1;
        text = history.grandparentTitle ?? '';
        break;
      case (MediaType.movie):
        lines = 3;
        text = history.title ?? '';
        break;
      default:
        lines = 2;
        text = history.title ?? '';
    }

    return Text(
      text,
      overflow: TextOverflow.ellipsis,
      maxLines: maxLines ?? lines,
      style: TextStyle(
        fontSize: fontSize,
      ),
    );
  }
}
