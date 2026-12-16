import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tautulli_remote/core/demo/demo_avatar_server.dart';
import 'package:tautulli_remote/core/demo/demo_client.dart';
import 'package:tautulli_remote/core/demo/demo_sanitizer.dart';
import 'package:tautulli_remote/core/demo/demo_scenario.dart';
import 'package:tautulli_remote/core/demo/demo_settings.dart';
import 'package:tautulli_remote/core/demo/demo_streams.dart';

const _server = 'abc123';

DemoSanitizer _sanitizer() => DemoSanitizer(
  replacements: {'Testerson': 'Parker'},
  hiddenPhrases: {'Testerson Home Videos', 'rude episode'},
);

const _users = [
  {'user_id': 300, 'friendly_name': 'Carol Testerson'},
  {'user_id': 100, 'friendly_name': 'Alice Smith'},
  {'user_id': 200, 'friendly_name': 'Bob'},
];

const _libraries = [
  {'section_id': 3, 'section_name': 'Testerson Home Videos', 'section_type': 'movie', 'count': 90},
  {'section_id': 2, 'section_name': 'Shows', 'section_type': 'show', 'count': 5},
  {'section_id': 1, 'section_name': 'Films', 'section_type': 'movie', 'count': 10},
  {'section_id': 4, 'section_name': 'Phone Pictures', 'section_type': 'photo', 'count': 99},
  {'section_id': 5, 'section_name': 'Kids Films', 'section_type': 'movie', 'agent': 'tv.plex.agents.movie'},
  {'section_id': 6, 'section_name': 'Camcorder', 'section_type': 'movie', 'agent': 'tv.plex.agents.none'},
];

dynamic _copy(Object json) => jsonDecode(jsonEncode(json));

void main() {
  test('a user keeps one persona on every row and screen', () {
    final sanitizer = _sanitizer()..learnUsers(_copy(_users));
    final history =
        sanitizer.process(
              _server,
              _copy([
                {'user_id': 100, 'friendly_name': 'Alice Smith', 'user': 'alice', 'user_thumb': 'https://plex.tv/a'},
                {'user_id': 200, 'friendly_name': 'Bob', 'user': 'bob'},
                {'user_id': '100', 'friendly_name': 'Alice Smith', 'user': 'alice'},
              ]),
            )
            as List;
    final user =
        sanitizer.process(
              _server,
              _copy({
                'user_id': 100,
                'friendly_name': 'Alice Smith',
                'username': 'alice',
                'email': 'alice@real.com',
              }),
            )
            as Map;

    expect(history[0]['friendly_name'], history[2]['friendly_name']);
    expect(history[0]['friendly_name'], isNot(history[1]['friendly_name']));
    expect(history[0]['friendly_name'], user['friendly_name']);
    expect(history[0]['friendly_name'], matches(r'^J[a-z]+ Doe$'));
    expect(history[0]['user_thumb'], '');
    final handle = (user['friendly_name'] as String).toLowerCase().replaceAll(' ', '');
    expect(user['username'], handle);
    expect(history[0]['user'], handle);
    expect(user['email'], '$handle@example.com');
    expect(jsonEncode([history, user]), isNot(contains('Alice')));
  });

  test('each persona has its own avatar once the avatar server is known', () {
    final sanitizer = _sanitizer()
      ..learnUsers(_copy(_users))
      ..avatarBase = 'http://127.0.0.1:1';
    final rows =
        sanitizer.process(
              _server,
              _copy([
                for (final user in _users) {...user, 'user_thumb': 'https://plex.tv/real'},
                {..._users.first, 'user_thumb': null},
              ]),
            )
            as List;
    final avatars = [for (final row in rows) row['user_thumb'] as String];

    expect(avatars, everyElement(matches(r'^http://127\.0\.0\.1:1/[A-Z]/[0-9a-f]{6}\.png$')));
    expect(avatars.last, avatars.first);
  });

  test('personas keep the real names\' alphabetical order, whatever order screens load', () {
    final first = _sanitizer()..learnUsers(_copy(_users));
    final second = _sanitizer()..learnUsers(_copy(_users.reversed.toList()));
    final rows = _copy([
      for (final name in ['Alice Smith', 'Bob', 'Carol Testerson'])
        _users.firstWhere((u) => u['friendly_name'] == name),
    ]);
    final names = [for (final row in first.process(_server, rows) as List) row['friendly_name'] as String];

    expect(names, [...names]..sort());
    expect((second.process(_server, _copy(_users[2])) as Map)['friendly_name'], names[1]);
  });

  test('graph user names become the same personas', () {
    final sanitizer = _sanitizer()..learnUsers(_copy(_users));
    final row = sanitizer.process(_server, _copy({'user_id': 200, 'friendly_name': 'Bob'})) as Map;
    final graph =
        sanitizer.process(
              _server,
              _copy({
                'categories': ['Bob', 'Alice Smith'],
                'series': [],
              }),
            )
            as Map;

    expect(graph['categories'][0], row['friendly_name']);
    expect(graph['categories'], isNot(contains('Alice Smith')));
  });

  test('addresses keep whether they are local, and repeat the same stand-in', () {
    final sanitizer = _sanitizer();
    final rows =
        sanitizer.process(
              _server,
              _copy([
                {'ip_address': '8.8.8.8'},
                {'ip_address': '10.0.0.5', 'ip_address_public': '8.8.8.8'},
                {'ip_address': '8.8.4.4'},
              ]),
            )
            as List;

    expect(rows[0]['ip_address'], startsWith('203.0.113.'));
    expect(rows[1]['ip_address'], startsWith('192.168.1.'));
    expect(rows[1]['ip_address_public'], rows[0]['ip_address']);
    expect(rows[2]['ip_address'], isNot(rows[0]['ip_address']));
    expect(sanitizer.geoLookup(rows[0]['ip_address'])['city'], isNotEmpty);
  });

  test('libraries keep their names, and hidden libraries and rows drop out of lists', () {
    final sanitizer = _sanitizer()..learnLibraries(_server, _copy(_libraries));
    final json =
        sanitizer.process(
              _server,
              _copy({
                'data': [
                  for (final library in _libraries) {...library, 'count': 1},
                ],
                'history': [
                  {'section_id': 3, 'title': 'Birthday'},
                  {'section_id': 4, 'media_type': 'photo'},
                  {'section_id': 6, 'title': 'Graduation'},
                  {'section_id': 1, 'title': 'Arrival'},
                  {'section_id': 1, 'title': 'The Rude Episode'},
                ],
              }),
            )
            as Map;

    expect([for (final row in json['data']) row['section_name']], ['Shows', 'Films', 'Kids Films']);
    expect([for (final row in json['history']) row['title']], ['Arrival']);
  });

  test('archived users and libraries are marked, and drop out of replies that leave them out', () {
    DemoSanitizer learned() =>
        DemoSanitizer(replacements: const {}, hiddenPhrases: const {}, archivedPhrases: {'bob', 'KIDS'})
          ..learnUsers(_copy(_users))
          ..learnLibraries(_server, _copy(_libraries));
    Map<String, dynamic> reply() => _copy({
      'users': [
        {'user_id': 100, 'friendly_name': 'Alice Smith', 'is_archived': 0},
        {'user_id': 200, 'friendly_name': 'Bob', 'is_archived': 0},
      ],
      'libraries': [
        {'section_id': 1, 'section_name': 'Films', 'is_archived': 0},
        {'section_id': 5, 'section_name': 'Kids Films', 'is_archived': 0},
      ],
      'history': [
        {'user_id': 100, 'section_id': 1, 'user_is_archived': 0, 'library_is_archived': 0},
        {'user_id': 100, 'section_id': 5, 'user_is_archived': 0, 'library_is_archived': 0},
        {'user_id': 200, 'section_id': 1, 'user_is_archived': 0, 'library_is_archived': 0},
      ],
    });

    final shown = learned().process(_server, reply()) as Map;
    final dropped = learned().process(_server, reply(), dropArchived: true) as Map;

    expect([for (final row in shown['users']) row['is_archived']], [0, 1]);
    expect([for (final row in shown['libraries']) row['is_archived']], [0, 1]);
    expect(
      [for (final row in shown['history']) (row['user_is_archived'], row['library_is_archived'])],
      [(0, 0), (0, 1), (1, 0)],
    );
    expect([dropped['users'].length, dropped['libraries'].length, dropped['history'].length], [1, 1, 1]);
  });

  test('private words are replaced anywhere, and the server name as a whole', () {
    final sanitizer = _sanitizer()..addServer('Smith Plex', 'Server One');
    final json =
        sanitizer.process(
              _server,
              _copy({
                'title': 'testerson family trip',
                'server': 'Smith Plex',
                'player': "Carol's iPhone",
                'platform': 'iOS',
                'channel_call_sign': 'WABC',
              }),
            )
            as Map;

    expect(json, {
      'title': 'Parker family trip',
      'server': 'Server One',
      'player': 'iOS',
      'platform': 'iOS',
      'channel_call_sign': 'KTRM',
    });
  });

  test('leaks lists where real values survive', () {
    final sanitizer = _sanitizer()..learnUsers(_copy(_users));

    expect(
      sanitizer.leaks({
        'rows': [
          {'note': 'Alice Smith'},
          {'note': 'a testerson trip'},
          {'note': 'Bob Dylan'},
        ],
      }),
      ['.rows[0].note', '.rows[1].note'],
    );
    expect(sanitizer.leaks({'note': 'nothing'}), isEmpty);
  });

  group('DemoStreams', () {
    const history = {
      'data': [
        {'rating_key': 11, 'media_type': 'movie', 'user_id': 100, 'friendly_name': 'Alice Smith', 'section_id': 1},
        {'rating_key': 12, 'media_type': 'movie', 'user_id': 200, 'friendly_name': 'Bob', 'section_id': 3},
        {'rating_key': 21, 'media_type': 'episode', 'user_id': 100, 'friendly_name': 'Alice Smith', 'section_id': 2},
        {'rating_key': 22, 'media_type': 'episode', 'user_id': 200, 'friendly_name': 'Bob', 'section_id': 2},
        {
          'rating_key': 24,
          'media_type': 'episode',
          'user_id': 300,
          'friendly_name': 'Carol Testerson',
          'section_id': 2,
        },
        {'rating_key': 31, 'media_type': 'track', 'user_id': 100, 'friendly_name': 'Alice Smith', 'section_id': 1},
      ],
    };
    Map<String, dynamic> metadata(String key) => {
      'rating_key': key,
      'title': 'Item $key',
      'media_type': const {'1': 'movie', '2': 'episode', '3': 'track'}[key[0]],
      'duration': '100000',
      'media_info': [
        {
          'container': 'mkv',
          'bitrate': '9000',
          'video_codec': 'hevc',
          'parts': [
            {
              'file': '/media/private.mkv',
              'streams': [
                {'type': '1', 'video_dynamic_range': 'HDR'},
              ],
            },
          ],
        },
      ],
    };
    Future<Object?> fetch(String cmd, Map<String, String> params) async =>
        _copy(cmd == 'get_history' ? history : metadata(params['rating_key']!));
    const movie = DemoStream(
      mediaType: 'movie',
      platform: 'tvOS',
      platformName: 'atv',
      product: 'Plex for Apple TV',
      start: 0.5,
    );
    const episode = DemoStream(
      mediaType: 'episode',
      platform: 'Chrome',
      platformName: 'chrome',
      product: 'Plex Web',
      state: 'paused',
      start: 0.2,
      decision: 'transcode',
    );
    const track = DemoStream(mediaType: 'track', platform: 'iOS', platformName: 'plexamp', product: 'Plexamp');
    Future<List<dynamic>> build(DemoStreams streams, [String standIn = 'Server One', DemoFetch? fetcher]) async {
      final data = <String, dynamic>{
        'sessions': [
          {'session_id': 'real'},
        ],
      };
      final sanitizer = _sanitizer()..learnLibraries(_server, _copy(_libraries));
      await streams.apply(_server, standIn, data, sanitizer, fetcher ?? fetch);
      return data['sessions'];
    }

    Map<String, dynamic> ofType(List<dynamic> sessions, String type) =>
        sessions.firstWhere((session) => session['media_type'] == type);

    test('builds sessions from history and metadata that move with the clock', () async {
      var time = DateTime(2026);
      final streams = DemoStreams(
        mode: 'overlay',
        pool: const [movie, episode],
        counts: const {'Server One': 2},
        now: () => time,
      );

      final first = await build(streams);
      time = time.add(const Duration(seconds: 10));
      final later = await build(streams);

      expect([for (final session in first) session['session_id']], ['real', 'demo-1', 'demo-2']);
      expect([ofType(first, 'movie')['title'], ofType(first, 'movie')['user_id']], ['Item 11', 100]);
      expect(ofType(first, 'episode')['title'], isIn(['Item 21', 'Item 22', 'Item 24']));
      expect(ofType(first, 'movie')['video_dynamic_range'], 'HDR');
      expect(
        [ofType(first, 'episode')['stream_video_codec'], ofType(first, 'episode')['quality_profile']],
        ['h264', '4 Mbps 720p'],
      );
      expect(first.toString(), isNot(contains('private.mkv')));
      expect([ofType(first, 'movie')['view_offset'], ofType(later, 'movie')['view_offset']], ['50000', '60000']);
      expect([ofType(first, 'episode')['view_offset'], ofType(later, 'episode')['view_offset']], ['20000', '20000']);
      expect(await streams.terminate(_server, {'session_id': 'real'}), isFalse);
      expect(await streams.terminate(_server, {'session_key': ofType(first, 'movie')['session_key']}), isTrue);
      expect([for (final session in await build(streams)) session['media_type']], [null, 'episode']);
    });

    test('a chosen item replaces the pick from history, unless it is not a playable item', () async {
      final sessions = await build(
        DemoStreams(
          mode: 'replace',
          pool: const [movie, episode],
          counts: const {'Server One': 2},
          items: const {
            'Server One': ['999', '23'],
          },
        ),
        'Server One',
        (cmd, params) async =>
            params['rating_key'] == '999' ? <String, dynamic>{'media_type': 'show'} : await fetch(cmd, params),
      );

      expect(sessions, hasLength(2));
      expect([for (final session in sessions) session['title']].where((title) => title == 'Item 23'), hasLength(1));
      expect({for (final session in sessions) session['user_id']}, hasLength(2));
    });

    test('streams include one of each allowed media type when the count allows', () async {
      for (var seed = 1; seed <= 20; seed++) {
        final sessions = await build(
          DemoStreams(
            mode: 'replace',
            pool: const [
              movie,
              DemoStream(mediaType: 'movie', platform: 'Roku', platformName: 'roku', product: 'Plex for Roku'),
              DemoStream(mediaType: 'movie', platform: 'Xbox', platformName: 'xbox', product: 'Plex for Xbox'),
              episode,
              track,
            ],
            counts: const {'Server One': 3},
            types: const {'movie', 'episode', 'track'},
            seed: seed,
          ),
        );

        expect(
          {for (final session in sessions) session['media_type']},
          {'movie', 'episode', 'track'},
          reason: 'seed $seed',
        );
      }
    });

    test('each server gets its count of streams of the allowed types, the same ones for a seed', () async {
      DemoStreams streams() => DemoStreams(
        mode: 'replace',
        pool: const [movie, episode, track],
        counts: const {'Server One': 3, 'Server Two': 0},
        types: const {'episode'},
        seed: 7,
      );

      final first = await build(streams());
      final again = await build(streams());

      expect([for (final session in first) session['media_type']], ['episode', 'episode', 'episode']);
      expect({for (final session in first) session['title']}, hasLength(3));
      expect([for (final session in again) session['title']], [for (final session in first) session['title']]);
      expect(await build(streams(), 'Server Two'), isEmpty);
    });
  });

  group('DemoClient', () {
    Map<String, dynamic> envelope(Object? data) => {
      'response': {'result': 'success', 'message': null, 'data': data},
    };

    test('learns the server once, sanitizes replies and answers geo lookups itself', () async {
      final commands = <String>[];
      final inner = MockClient((request) async {
        final cmd = request.url.queryParameters['cmd']!;
        commands.add(cmd);
        expect(request.url.queryParameters['apikey'], 'token');
        final data = switch (cmd) {
          'get_user_names' => _users,
          'get_library_names' => _libraries,
          'get_server_info' => {'pms_name': 'Smith Plex'},
          _ => {
            'sessions': [
              {'user_id': 100, 'friendly_name': 'Alice Smith', 'section_id': 3, 'section_name': 'x'},
              {'user_id': 200, 'friendly_name': 'Bob', 'section_id': 1, 'library_name': 'Films'},
            ],
          },
        };
        return http.Response(jsonEncode(envelope(data)), 200, headers: {'content-type': 'application/json'});
      });
      final client = DemoClient(
        inner,
        tautulliId: _server,
        serverName: 'Smith Plex',
        serverStandIn: 'Server One',
        sanitizer: _sanitizer(),
      );
      Future<Map<String, dynamic>> get(String cmd, [Map<String, String> params = const {}]) async {
        final response = await client.get(
          Uri.https('example.com', '/api/v2', {'cmd': cmd, 'apikey': 'token', 'app': 'true', ...params}),
        );
        return (jsonDecode(response.body) as Map<String, dynamic>)['response']['data'];
      }

      final activity = await get('get_activity');
      await get('get_activity');
      final serverInfo = await get('get_server_info');
      final geo = await get('get_geoip_lookup', {'ip_address': '203.0.113.10'});

      expect(commands, ['get_user_names', 'get_library_names', 'get_activity', 'get_activity', 'get_server_info']);
      expect(activity['sessions'], hasLength(1));
      expect(activity['sessions'][0]['library_name'], 'Films');
      expect(activity['sessions'][0]['friendly_name'], isNot('Bob'));
      expect(serverInfo['pms_name'], 'Smith Plex');
      expect(geo['city'], isNotEmpty);
    });

    test('leaves archived users out where the server would, unless the request asks for them', () async {
      final inner = MockClient((request) async {
        final cmd = request.url.queryParameters['cmd'];
        if (cmd == 'get_user_names' || cmd == 'get_library_names') {
          expect(request.url.queryParameters['include_archived'], '1');
        }
        final data = switch (cmd) {
          'get_user_names' => _users,
          'get_library_names' => _libraries,
          _ => [
            {'user_id': 100, 'friendly_name': 'Alice Smith', 'is_archived': 0},
            {'user_id': 200, 'friendly_name': 'Bob', 'is_archived': 0},
          ],
        };
        return http.Response(jsonEncode(envelope(data)), 200);
      });
      final client = DemoClient(
        inner,
        tautulliId: _server,
        serverName: 'Smith Plex',
        serverStandIn: 'Server One',
        sanitizer: DemoSanitizer(replacements: const {}, hiddenPhrases: const {}, archivedPhrases: {'bob'}),
      );
      Future<List<dynamic>> get(String cmd, [Map<String, String> params = const {}]) async {
        final response = await client.get(Uri.https('example.com', '/api/v2', {'cmd': cmd, ...params}));
        return (jsonDecode(response.body) as Map<String, dynamic>)['response']['data'];
      }

      expect(await get('get_users_table'), hasLength(1));
      expect(
        [
          for (final row in await get('get_users_table', {'include_archived': '1'})) row['is_archived'],
        ],
        [0, 1],
      );
      expect([for (final row in await get('get_activity')) row['is_archived']], [0, 1]);
    });

    test('replaces activity with scripted streams and ends them without the server', () async {
      final commands = <String>[];
      final inner = MockClient((request) async {
        final query = request.url.queryParameters;
        commands.add(query['cmd']!);
        final data = switch (query['cmd']) {
          'get_user_names' => _users,
          'get_library_names' => _libraries,
          'get_history' => {
            'data': [
              {'rating_key': 11, 'media_type': 'movie', 'user_id': 100, 'friendly_name': 'Alice Smith'},
            ],
          },
          'get_metadata' => {
            'rating_key': query['rating_key'],
            'title': 'Arrival',
            'media_type': 'movie',
            'duration': '1000',
          },
          _ => {
            'sessions': [
              {'session_id': 'real', 'friendly_name': 'Bob', 'user_id': 200},
            ],
          },
        };
        return http.Response(jsonEncode(envelope(data)), 200);
      });
      final client = DemoClient(
        inner,
        tautulliId: _server,
        serverName: 'Smith Plex',
        serverStandIn: 'Server One',
        sanitizer: _sanitizer(),
        streams: DemoStreams(
          mode: 'replace',
          pool: const [DemoStream(mediaType: 'movie', platform: 'iOS', platformName: 'ios', product: 'Plex')],
          counts: const {'Server One': 1},
        ),
      );
      Future<Map<String, dynamic>> get(String cmd, [Map<String, String> params = const {}]) async {
        final response = await client.get(Uri.https('example.com', '/api/v2', {'cmd': cmd, ...params}));
        return (jsonDecode(response.body) as Map<String, dynamic>)['response'];
      }

      final sessions = (await get('get_activity'))['data']['sessions'] as List;
      final terminated = await get('terminate_session', {'session_id': 'demo-1'});
      final after = (await get('get_activity'))['data']['sessions'] as List;

      expect([for (final session in sessions) session['title']], ['Arrival']);
      expect(sessions[0]['friendly_name'], matches(r'^J[a-z]+ Doe$'));
      expect(sessions[0]['ip_address'], startsWith('203.0.113.'));
      expect(terminated['result'], 'success');
      expect(after, isEmpty);
      expect(commands, isNot(contains('terminate_session')));
    });

    test('the avatar server draws a picture for each path', () async {
      final client = HttpClient();
      final request = await client.getUrl(Uri.parse('${await DemoAvatarServer.base}/Q/e53935.png'));
      final response = await request.close();
      final bytes = await response.fold<List<int>>([], (all, chunk) => all..addAll(chunk));
      client.close();

      expect(response.statusCode, 200);
      expect(bytes.take(4), [0x89, 0x50, 0x4E, 0x47]);
    });

    test('passes a reply it cannot read through untouched', () async {
      final inner = MockClient((request) async => http.Response('<html>Authorization Required</html>', 401));
      final client = DemoClient(
        inner,
        tautulliId: _server,
        serverName: 'Smith Plex',
        serverStandIn: 'Server One',
        sanitizer: _sanitizer(),
      );

      final response = await client.get(Uri.https('example.com', '/api/v2', {'cmd': 'get_history'}));

      expect(response.statusCode, 401);
      expect(response.body, '<html>Authorization Required</html>');
    });
  });

  group('DemoSettings', () {
    test('saves changes on the device, starts the demo layer over with them and resets to the env file', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final settings = DemoSettings.instance..load(preferences);
      final sanitizer = DemoSanitizer.instance;

      await settings.save({...settings.values, 'DEMO_HIDE': ' Home Videos ', 'DEMO_STREAMS': 'replace'});

      expect(jsonDecode(preferences.getString('demo_settings')!), {
        'DEMO_HIDE': 'Home Videos',
        'DEMO_STREAMS': 'replace',
      });
      expect(DemoSanitizer.instance, isNot(same(sanitizer)));
      expect(DemoSanitizer.instance.hiddenPhrases, {'home videos'});
      expect(DemoStreams.instance.mode, 'replace');
      expect((DemoSettings()..load(preferences))['DEMO_HIDE'], 'Home Videos');
      expect(DemoSettings.envText(settings.values), 'DEMO_HIDE=Home Videos\nDEMO_STREAMS=replace');

      await settings.reset();

      expect(preferences.getString('demo_settings'), isNull);
      expect([settings['DEMO_HIDE'], DemoStreams.instance.mode], ['', '']);
    });
  });
}
