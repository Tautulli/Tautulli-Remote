import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

import '../../../../core/types/stream_decision.dart';
import '../../../../core/types/subtitle_decision.dart';
import '../../../../core/utilities/cast.dart';

part 'stream_data_model.g.dart';

@JsonSerializable(createToJson: false)
class StreamDataModel extends Equatable {
  @JsonKey(name: 'audio_channels', fromJson: Cast.castToInt)
  final int? audioChannels;
  @JsonKey(name: 'audio_codec', fromJson: Cast.castToString)
  final String? audioCodec;
  @JsonKey(name: 'audio_language', fromJson: Cast.castToString)
  final String? audioLanguage;
  @JsonKey(name: 'container', fromJson: Cast.castToString)
  final String? container;
  @JsonKey(name: 'optimized_version', fromJson: Cast.castToBool)
  final bool? optimizedVersion;
  @JsonKey(name: 'optimized_version_profile', fromJson: Cast.castToString)
  final String? optimizedVersionProfile;
  @JsonKey(name: 'optimized_version_title', fromJson: Cast.castToString)
  final String? optimizedVersionTitle;
  @JsonKey(name: 'quality_profile', fromJson: Cast.castToString)
  final String? qualityProfile;
  @JsonKey(name: 'stream_audio_channels', fromJson: Cast.castToInt)
  final int? streamAudioChannels;
  @JsonKey(name: 'stream_audio_codec', fromJson: Cast.castToString)
  final String? streamAudioCodec;
  @JsonKey(name: 'stream_audio_decision', fromJson: Cast.castStringToStreamDecision)
  final StreamDecision? streamAudioDecision;
  @JsonKey(name: 'stream_audio_language', fromJson: Cast.castToString)
  final String? streamAudioLanguage;
  @JsonKey(name: 'stream_bitrate', fromJson: Cast.castToInt)
  final int? streamBitrate;
  @JsonKey(name: 'stream_container', fromJson: Cast.castToString)
  final String? streamContainer;
  @JsonKey(name: 'stream_container_decision', fromJson: Cast.castStringToStreamDecision)
  final StreamDecision? streamContainerDecision;
  @JsonKey(name: 'stream_subtitle_codec', fromJson: Cast.castToString)
  final String? streamSubtitleCodec;
  @JsonKey(name: 'stream_subtitle_decision', fromJson: Cast.castStringToSubtitleDecision)
  final SubtitleDecision? streamSubtitleDecision;
  @JsonKey(name: 'stream_subtitle_language', fromJson: Cast.castToString)
  final String? streamSubtitleLanguage;
  @JsonKey(name: 'stream_video_bitrate', fromJson: Cast.castToInt)
  final int? streamVideoBitrate;
  @JsonKey(name: 'stream_video_codec', fromJson: Cast.castToString)
  final String? streamVideoCodec;
  @JsonKey(name: 'stream_video_decision', fromJson: Cast.castStringToStreamDecision)
  final StreamDecision? streamVideoDecision;
  @JsonKey(name: 'stream_video_dynamic_range', fromJson: Cast.castToString)
  final String? streamVideoDynamicRange;
  @JsonKey(name: 'stream_video_full_resolution', fromJson: Cast.castToString)
  final String? streamVideoFullResolution;
  @JsonKey(name: 'subtitle_codec', fromJson: Cast.castToString)
  final String? subtitleCodec;
  @JsonKey(name: 'subtitle_language', fromJson: Cast.castToString)
  final String? subtitleLanguage;
  @JsonKey(name: 'subtitles', fromJson: Cast.castToBool)
  final bool? subtitles;
  @JsonKey(name: 'transcode_hw_decoding', fromJson: Cast.castToBool)
  final bool? transcodeHwDecoding;
  @JsonKey(name: 'transcode_hw_encoding', fromJson: Cast.castToBool)
  final bool? transcodeHwEncoding;
  @JsonKey(name: 'video_bitrate', fromJson: Cast.castToInt)
  final int? videoBitrate;
  @JsonKey(name: 'video_codec', fromJson: Cast.castToString)
  final String? videoCodec;
  @JsonKey(name: 'video_dynamic_range', fromJson: Cast.castToString)
  final String? videoDynamicRange;
  @JsonKey(name: 'video_full_resolution', fromJson: Cast.castToString)
  final String? videoFullResolution;

  const StreamDataModel({
    this.audioChannels,
    this.audioCodec,
    this.audioLanguage,
    this.container,
    this.optimizedVersion,
    this.optimizedVersionProfile,
    this.optimizedVersionTitle,
    this.qualityProfile,
    this.streamAudioChannels,
    this.streamAudioCodec,
    this.streamAudioDecision,
    this.streamAudioLanguage,
    this.streamBitrate,
    this.streamContainer,
    this.streamContainerDecision,
    this.streamSubtitleCodec,
    this.streamSubtitleDecision,
    this.streamSubtitleLanguage,
    this.streamVideoBitrate,
    this.streamVideoCodec,
    this.streamVideoDecision,
    this.streamVideoDynamicRange,
    this.streamVideoFullResolution,
    this.subtitleCodec,
    this.subtitleLanguage,
    this.subtitles,
    this.transcodeHwDecoding,
    this.transcodeHwEncoding,
    this.videoBitrate,
    this.videoCodec,
    this.videoDynamicRange,
    this.videoFullResolution,
  });

  factory StreamDataModel.fromJson(Map<String, dynamic> json) => _$StreamDataModelFromJson(json);

  @override
  List<Object?> get props => [
    audioChannels,
    audioCodec,
    audioLanguage,
    container,
    optimizedVersion,
    optimizedVersionProfile,
    optimizedVersionTitle,
    qualityProfile,
    streamAudioChannels,
    streamAudioCodec,
    streamAudioDecision,
    streamAudioLanguage,
    streamBitrate,
    streamContainer,
    streamContainerDecision,
    streamSubtitleCodec,
    streamSubtitleDecision,
    streamSubtitleLanguage,
    streamVideoBitrate,
    streamVideoCodec,
    streamVideoDecision,
    streamVideoDynamicRange,
    streamVideoFullResolution,
    subtitleCodec,
    subtitleLanguage,
    subtitles,
    transcodeHwDecoding,
    transcodeHwEncoding,
    videoBitrate,
    videoCodec,
    videoDynamicRange,
    videoFullResolution,
  ];
}
