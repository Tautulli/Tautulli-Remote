import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:gap/gap.dart';
import 'package:quiver/strings.dart';

import '../../../../../core/helpers/data_unit_helper.dart';
import '../../../../../core/types/media_type.dart';
import '../../../../../core/types/stream_decision.dart';
import '../../../../../core/types/subtitle_decision.dart';
import '../../../../../core/widgets/base/details_item_column.dart';
import '../../../../../core/widgets/base/details_item_row.dart';
import '../../../../../translations/locale_keys.g.dart';
import '../../../data/models/stream_data_model.dart';

class StreamDataDetails extends StatelessWidget {
  final StreamDataModel streamData;
  final MediaType? mediaType;
  final String streamDecision;
  final Color titleColor;
  final List<String> alignWith;

  static const titleKeys = [
    LocaleKeys.quality_title,
    LocaleKeys.optimized_title,
    LocaleKeys.stream_title,
    LocaleKeys.video_title,
    LocaleKeys.codec_title,
    LocaleKeys.resolution_title,
    LocaleKeys.bitrate_title,
    LocaleKeys.dynamic_range_title,
    LocaleKeys.audio_title,
    LocaleKeys.channels_title,
    LocaleKeys.language_title,
    LocaleKeys.container_title,
    LocaleKeys.format_title,
    LocaleKeys.subtitle_title,
  ];

  const StreamDataDetails({
    super.key,
    required this.streamData,
    required this.mediaType,
    required this.streamDecision,
    required this.titleColor,
    this.alignWith = const [],
  });

  @override
  Widget build(BuildContext context) {
    final data = streamData;
    final bool hasVideo = mediaType != MediaType.track && mediaType != MediaType.photo;
    final bool hasAudio = mediaType != MediaType.photo;
    final bool videoTranscode = data.streamVideoDecision == StreamDecision.transcode;

    Widget? row(String title, String? value) =>
        isBlank(value) ? null : DetailsItemRow(title: title, item: Text(value!), titleColor: titleColor);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: DetailsItemColumn(
        alignWith: alignWith,
        children: [
          ?row(LocaleKeys.quality_title.tr(), _quality(data)),
          if (data.optimizedVersion == true)
            ?row(LocaleKeys.optimized_title.tr(), '${data.optimizedVersionProfile} ${data.optimizedVersionTitle}'),
          ?row(LocaleKeys.stream_title.tr(), streamDecision),
          if (hasVideo) ...[
            const Gap(8),
            ?row(LocaleKeys.video_title.tr(), _decision(data.streamVideoDecision)),
            ?row(
              LocaleKeys.codec_title.tr(),
              _change(
                _upper(data.videoCodec, hardware: videoTranscode && data.transcodeHwDecoding == true),
                _upper(data.streamVideoCodec, hardware: videoTranscode && data.transcodeHwEncoding == true),
              ),
            ),
            ?row(
              LocaleKeys.resolution_title.tr(),
              _change(data.videoFullResolution, data.streamVideoFullResolution),
            ),
            ?row(
              LocaleKeys.bitrate_title.tr(),
              _change(_bitrate(data.videoBitrate), _bitrate(data.streamVideoBitrate)),
            ),
            ?row(LocaleKeys.dynamic_range_title.tr(), _change(data.videoDynamicRange, data.streamVideoDynamicRange)),
          ],
          if (hasAudio) ...[
            const Gap(8),
            ?row(LocaleKeys.audio_title.tr(), _decision(data.streamAudioDecision)),
            ?row(LocaleKeys.codec_title.tr(), _change(_upper(data.audioCodec), _upper(data.streamAudioCodec))),
            ?row(
              LocaleKeys.channels_title.tr(),
              _change(_channels(data.audioChannels), _channels(data.streamAudioChannels)),
            ),
            ?row(LocaleKeys.language_title.tr(), _change(data.audioLanguage, data.streamAudioLanguage)),
          ],
          const Gap(8),
          ?row(
            LocaleKeys.container_title.tr(),
            data.streamContainerDecision == StreamDecision.transcode
                ? LocaleKeys.converting_title.tr()
                : LocaleKeys.direct_play_title.tr(),
          ),
          ?row(LocaleKeys.format_title.tr(), _change(_upper(data.container), _upper(data.streamContainer))),
          if (hasVideo) ...[
            const Gap(8),
            ?row(
              LocaleKeys.subtitle_title.tr(),
              data.subtitles == true ? _subtitleDecision(data.streamSubtitleDecision) : LocaleKeys.none_title.tr(),
            ),
            if (data.subtitles == true) ...[
              ?row(LocaleKeys.codec_title.tr(), _change(_upper(data.subtitleCodec), _upper(data.streamSubtitleCodec))),
              ?row(LocaleKeys.language_title.tr(), _change(data.subtitleLanguage, data.streamSubtitleLanguage)),
            ],
          ],
        ],
      ),
    );
  }

  String? _quality(StreamDataModel data) {
    final String? profile = data.qualityProfile;
    final int? bitrate = data.streamBitrate;

    if (isBlank(profile) || profile == 'Unknown' || mediaType == MediaType.photo || bitrate == null || bitrate == 0) {
      return profile;
    }
    return '$profile (${DataUnitHelper.bitrate(bitrate, fractionDigits: 1)})';
  }

  static String? _change(String? source, String? stream) {
    if (isBlank(stream) || stream == source) return source;
    if (isBlank(source)) return stream;
    return '$source → $stream';
  }

  static String? _upper(String? codec, {bool hardware = false}) {
    if (isBlank(codec)) return null;
    return '${codec!.toUpperCase()}${hardware ? ' (HW)' : ''}';
  }

  static String? _bitrate(int? kiloBitsPerSecond) {
    if (kiloBitsPerSecond == null || kiloBitsPerSecond == 0) return null;
    return DataUnitHelper.bitrate(kiloBitsPerSecond, fractionDigits: 1);
  }

  static String? _channels(int? channels) {
    if (channels == null || channels == 0) return null;
    return channels >= 6 ? '${channels - 1}.1' : '$channels.0';
  }

  static String _decision(StreamDecision? decision) {
    return switch (decision) {
      StreamDecision.transcode => LocaleKeys.transcode_title.tr(),
      StreamDecision.copy => LocaleKeys.direct_stream_title.tr(),
      _ => LocaleKeys.direct_play_title.tr(),
    };
  }

  static String _subtitleDecision(SubtitleDecision? decision) {
    return switch (decision) {
      SubtitleDecision.transcode => LocaleKeys.transcode_title.tr(),
      SubtitleDecision.copy => LocaleKeys.direct_stream_title.tr(),
      SubtitleDecision.burn => LocaleKeys.burn_title.tr(),
      _ => LocaleKeys.direct_play_title.tr(),
    };
  }
}
