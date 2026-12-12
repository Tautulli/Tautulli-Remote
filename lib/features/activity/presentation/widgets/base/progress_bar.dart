import 'package:flutter/widgets.dart';

import '../../../../../core/types/media_type.dart';
import '../../../data/models/activity_model.dart';

class ProgressBar extends StatelessWidget {
  final ActivityModel activity;
  final Color backgroundColor;
  final Color transcodeColor;
  final Color progressColor;

  const ProgressBar({
    super.key,
    required this.activity,
    required this.backgroundColor,
    required this.transcodeColor,
    required this.progressColor,
  });

  @override
  Widget build(BuildContext context) {
    late int transcodeProgress;
    late int progressPercent;

    if (activity.mediaType == MediaType.photo || activity.live == true) {
      transcodeProgress = 0;
      progressPercent = 100;
    } else {
      // This is a more accurate way to identify transcode progress as Plex does some weird stuff with transcodeProgress
      // Only use transcodeProgress as a fall back
      if ((activity.transcodeMaxOffsetAvailable, activity.playbackDuration) case (
        final maxOffsetAvailable?,
        final length?,
      ) when activity.progressPercent != null && length > Duration.zero) {
        transcodeProgress = (maxOffsetAvailable * 1000 / length.inMilliseconds * 100).floor();
      } else {
        if (activity.transcodeProgress != null && activity.transcodeProgress!.isNegative) {
          transcodeProgress = activity.transcodeProgress! * -1;
        } else {
          transcodeProgress = activity.transcodeProgress ?? 0;
        }
      }

      progressPercent = activity.progressPercent ?? 0;
    }

    return Container(
      height: 5,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildBar(transcodeColor, transcodeProgress),
          _buildBar(progressColor, activity.live != true ? progressPercent : 100),
        ],
      ),
    );
  }

  Widget _buildBar(Color color, int percent) {
    return FractionallySizedBox(
      alignment: Alignment.centerLeft,
      widthFactor: (percent / 100).clamp(0.0, 1.0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}
