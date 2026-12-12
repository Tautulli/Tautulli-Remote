import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/helpers/history_filter_helper.dart';

void main() {
  test('a group with nothing checked is no filter, and other groups are kept', () {
    const all = {
      'movie': true,
      'episode': true,
      'track': true,
      'live': true,
      'directPlay': true,
      'directStream': true,
      'transcode': true,
    };

    expect(HistoryFilterHelper.normalize({}), all);
    expect(
      HistoryFilterHelper.normalize({
        ...all,
        'movie': false,
        'episode': false,
        'track': false,
        'live': false,
        'transcode': false,
      }),
      {...all, 'transcode': false},
    );
    expect(
      HistoryFilterHelper.normalize({...all, 'directPlay': false, 'directStream': false, 'transcode': false}),
      all,
    );
    expect(HistoryFilterHelper.normalize({'episode': false}), {...all, 'episode': false});
  });
}
