import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/types/stream_decision.dart';
import 'package:tautulli_remote/features/history/data/models/stream_data_model.dart';

void main() {
  test('get_stream_data sends missing values as empty strings', () {
    final streamData = StreamDataModel.fromJson(const {
      'video_bitrate': 18200,
      'stream_video_bitrate': '',
      'audio_channels': '',
      'subtitles': '',
      'stream_video_decision': '',
    });

    expect(streamData.videoBitrate, 18200);
    expect(streamData.streamVideoBitrate, isNull);
    expect(streamData.audioChannels, isNull);
    expect(streamData.subtitles, isFalse);
    expect(streamData.streamVideoDecision, StreamDecision.none);
  });
}
