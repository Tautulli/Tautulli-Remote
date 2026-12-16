import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'demo_avatar_server.dart';
import 'demo_sanitizer.dart';
import 'demo_streams.dart';

/// Wraps the HTTP client of one server's API calls in demo builds and passes every reply through
/// [DemoSanitizer] before the tautulli package parses it.
class DemoClient extends http.BaseClient {
  final http.Client _inner;
  final String tautulliId;
  final String serverStandIn;
  final DemoSanitizer _sanitizer;
  final DemoStreams _streams;

  DemoClient(
    this._inner, {
    required this.tautulliId,
    required String serverName,
    required this.serverStandIn,
    DemoSanitizer? sanitizer,
    DemoStreams? streams,
  }) : _sanitizer = sanitizer ?? DemoSanitizer.instance,
       _streams = streams ?? DemoStreams.instance {
    _sanitizer.addServer(serverName, serverStandIn);
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final cmd = request.url.queryParameters['cmd'];
    if (cmd == 'terminate_session' && await _streams.terminate(tautulliId, request.url.queryParameters)) {
      return _json(request, 200, {
        'response': {'result': 'success', 'message': 'Session terminated.', 'data': null},
      });
    }
    if (cmd == null || DemoSanitizer.passthroughCommands.contains(cmd)) return _inner.send(request);

    if (cmd == 'get_geoip_lookup') {
      final geo = _sanitizer.geoLookup(request.url.queryParameters['ip_address'] ?? '');
      return _json(request, 200, {
        'response': {'result': 'success', 'message': null, 'data': geo},
      });
    }

    await (_sanitizer.primed[tautulliId] ??= _learn(request).catchError((Object _) {
      _sanitizer.primed.remove(tautulliId);
    }));

    final response = await http.Response.fromStream(await _inner.send(request));
    final Object? json;
    try {
      json = jsonDecode(response.body);
    } catch (_) {
      return _bytes(request, response.statusCode, response.bodyBytes, response.headers);
    }
    final envelope = json is Map<String, dynamic> ? json['response'] : null;
    if (envelope is! Map<String, dynamic> || !envelope.containsKey('data')) {
      return _bytes(request, response.statusCode, response.bodyBytes, response.headers);
    }

    final data = envelope['data'];
    if (cmd == 'get_activity' && data is Map<String, dynamic>) {
      await _streams.apply(tautulliId, serverStandIn, data, _sanitizer, (cmd, params) => _fetch(request, cmd, params));
    }
    envelope['data'] = _sanitizer.process(
      tautulliId,
      envelope['data'],
      dropArchived:
          DemoSanitizer.archiveFilteredCommands.contains(cmd) && request.url.queryParameters['include_archived'] != '1',
    );
    if (kDebugMode) {
      final leaks = _sanitizer.leaks(envelope['data']);
      if (leaks.isNotEmpty) debugPrint('DEMO_DATA: $cmd still has real values at $leaks');
    }
    return _json(request, response.statusCode, json, response.headers);
  }

  /// Starts the avatar server and fetches the server's users and libraries, so stand-ins are assigned
  /// in a fixed order.
  Future<void> _learn(http.BaseRequest original) async {
    if (_sanitizer.avatarBase.isEmpty) _sanitizer.avatarBase = await DemoAvatarServer.base;
    _sanitizer.learnUsers(await _fetch(original, 'get_user_names', {'include_archived': '1'}));
    _sanitizer.learnLibraries(tautulliId, await _fetch(original, 'get_library_names', {'include_archived': '1'}));
  }

  Future<Object?> _fetch(http.BaseRequest original, String cmd, [Map<String, String> params = const {}]) async {
    final query = original.url.queryParameters;
    final request = http.Request(
      'GET',
      original.url.replace(
        queryParameters: {
          'cmd': cmd,
          if (query['apikey'] != null) 'apikey': query['apikey']!,
          if (query['app'] != null) 'app': query['app']!,
          ...params,
        },
      ),
    )..headers.addAll(original.headers);
    final response = await http.Response.fromStream(await _inner.send(request));
    return (jsonDecode(response.body) as Map<String, dynamic>)['response']['data'];
  }

  http.StreamedResponse _json(
    http.BaseRequest request,
    int statusCode,
    Object? json, [
    Map<String, String> headers = const {},
  ]) {
    return _bytes(request, statusCode, utf8.encode(jsonEncode(json)), {
      ...headers,
      'content-type': 'application/json; charset=utf-8',
    });
  }

  http.StreamedResponse _bytes(http.BaseRequest request, int statusCode, List<int> bytes, Map<String, String> headers) {
    return http.StreamedResponse(
      Stream.value(bytes),
      statusCode,
      contentLength: bytes.length,
      request: request,
      headers: {...headers, 'content-length': '${bytes.length}'},
    );
  }
}
