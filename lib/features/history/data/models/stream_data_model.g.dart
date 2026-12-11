// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stream_data_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StreamDataModel _$StreamDataModelFromJson(
  Map<String, dynamic> json,
) => StreamDataModel(
  audioChannels: Cast.castToInt(json['audio_channels']),
  audioCodec: Cast.castToString(json['audio_codec']),
  audioLanguage: Cast.castToString(json['audio_language']),
  container: Cast.castToString(json['container']),
  optimizedVersion: Cast.castToBool(json['optimized_version']),
  optimizedVersionProfile: Cast.castToString(json['optimized_version_profile']),
  optimizedVersionTitle: Cast.castToString(json['optimized_version_title']),
  qualityProfile: Cast.castToString(json['quality_profile']),
  streamAudioChannels: Cast.castToInt(json['stream_audio_channels']),
  streamAudioCodec: Cast.castToString(json['stream_audio_codec']),
  streamAudioDecision: Cast.castStringToStreamDecision(
    json['stream_audio_decision'] as String?,
  ),
  streamAudioLanguage: Cast.castToString(json['stream_audio_language']),
  streamBitrate: Cast.castToInt(json['stream_bitrate']),
  streamContainer: Cast.castToString(json['stream_container']),
  streamContainerDecision: Cast.castStringToStreamDecision(
    json['stream_container_decision'] as String?,
  ),
  streamSubtitleCodec: Cast.castToString(json['stream_subtitle_codec']),
  streamSubtitleDecision: Cast.castStringToSubtitleDecision(
    json['stream_subtitle_decision'] as String?,
  ),
  streamSubtitleLanguage: Cast.castToString(json['stream_subtitle_language']),
  streamVideoBitrate: Cast.castToInt(json['stream_video_bitrate']),
  streamVideoCodec: Cast.castToString(json['stream_video_codec']),
  streamVideoDecision: Cast.castStringToStreamDecision(
    json['stream_video_decision'] as String?,
  ),
  streamVideoDynamicRange: Cast.castToString(
    json['stream_video_dynamic_range'],
  ),
  streamVideoFullResolution: Cast.castToString(
    json['stream_video_full_resolution'],
  ),
  subtitleCodec: Cast.castToString(json['subtitle_codec']),
  subtitleLanguage: Cast.castToString(json['subtitle_language']),
  subtitles: Cast.castToBool(json['subtitles']),
  transcodeHwDecoding: Cast.castToBool(json['transcode_hw_decoding']),
  transcodeHwEncoding: Cast.castToBool(json['transcode_hw_encoding']),
  videoBitrate: Cast.castToInt(json['video_bitrate']),
  videoCodec: Cast.castToString(json['video_codec']),
  videoDynamicRange: Cast.castToString(json['video_dynamic_range']),
  videoFullResolution: Cast.castToString(json['video_full_resolution']),
);
