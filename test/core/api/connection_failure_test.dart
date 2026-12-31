import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/api/tautulli_connection_adapter.dart';
import 'package:tautulli_remote/core/database/data/models/server_model.dart';
import 'package:tautulli_remote/core/error/failure.dart';
import 'package:tautulli_remote/core/helpers/failure_helper.dart';
import 'package:tautulli_remote/features/logging/domain/usecases/logging.dart';
import 'package:tautulli_remote/features/settings/domain/usecases/settings.dart';

// The body Tautulli 2.19 sends (no_password_gate in plexpy/webstart.py).
const _refusal =
    'Tautulli refused this connection because no password is set and you are not on the local network.\n\n'
    'Connect to Tautulli from the local network to set a password in the Settings.\n';

class _Settings extends Fake implements Settings {
  final ServerModel server;

  _Settings(this.server);

  @override
  Future<ServerModel?> getServerByTautulliId(String tautulliId) async => server;

  @override
  List<int> getCustomCertHashList() => [];

  @override
  int getServerTimeout() => 5;
}

class _Logging extends Fake implements Logging {
  @override
  void warning(dynamic message, [dynamic exception, StackTrace? stackTrace]) {}
}

const _oldVersion =
    'Device registration failed: Tautulli version v2.1.0 does not meet the minimum requirement of v2.2.0.';

String _apiError(String message) => jsonEncode({
  'response': {'result': 'error', 'message': message, 'data': {}},
});

Future<String> _serve(String body, {int status = 403}) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(() => server.close(force: true));
  server.listen((request) {
    request.response
      ..statusCode = status
      ..headers.contentType = ContentType.text
      ..write(body)
      ..close();
  });
  return '127.0.0.1:${server.port}';
}

/// Answers every connection with [answer], whatever was asked, and closes it.
Future<String> _serveRaw(String answer) async {
  final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(server.close);
  server.listen((client) {
    client.listen((_) {
      client.write(answer);
      client.close();
    }, onError: (_) {});
  });
  return '127.0.0.1:${server.port}';
}

Future<String> _unreachable() async {
  final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final domain = '127.0.0.1:${socket.port}';
  await socket.close();
  return domain;
}

Future<Failure> _failure(
  String primary, {
  String? secondary,
  bool primaryActive = true,
  String protocol = 'http',
}) async {
  final adapter = TautulliConnectionAdapter(
    settings: _Settings(
      ServerModel(
        sortIndex: 0,
        plexName: 'Plex',
        plexIdentifier: 'plex',
        tautulliId: 'tautulli',
        primaryConnectionAddress: '$protocol://$primary',
        primaryConnectionProtocol: protocol,
        primaryConnectionDomain: primary,
        secondaryConnectionAddress: secondary == null ? null : 'http://$secondary',
        secondaryConnectionProtocol: secondary == null ? null : 'http',
        secondaryConnectionDomain: secondary,
        deviceToken: 'token',
        primaryActive: primaryActive,
        pushRegistered: false,
        plexPass: false,
        customHeaders: const [],
      ),
    ),
    logging: _Logging(),
  );
  try {
    await adapter.call(tautulliId: 'tautulli', action: (client) => client.execute('get_activity'));
  } catch (e) {
    return FailureHelper.castToFailure(e);
  }
  fail('The call should have failed');
}

void main() {
  test('a no-password refusal gets its own failure', () async {
    expect(await _failure(await _serve(_refusal)), NoPasswordFailure());
  });

  test('any other 403 stays a server failure', () async {
    expect(await _failure(await _serve('Forbidden')), ServerFailure('Forbidden'));
  });

  test('an error from Tautulli itself is reported whichever address sent it', () async {
    final home = await _unreachable();
    for (final (public, failure) in [
      (await _serve(_refusal), NoPasswordFailure()),
      (await _serve(_apiError('Invalid apikey'), status: 401), InvalidApiKeyFailure()),
      (await _serve(_apiError('Failed to terminate session: no session.'), status: 400), TerminateStreamFailure()),
      (await _serve(_apiError(_oldVersion), status: 400), ServerVersionFailure()),
      (await _serve(_apiError('API not enabled'), status: 404), ApiDisabledFailure()),
    ]) {
      expect(await _failure(home, secondary: public, primaryActive: false), failure);
      expect(await _failure(home, secondary: public), failure);
    }
  });

  test('an answer from something other than Tautulli is told apart', () async {
    for (final (body, status, failure) in [
      ('<html>Sign in</html>', 200, NotTautulliFailure()),
      ('[]', 200, NotTautulliFailure()),
      ('{}', 200, NotTautulliFailure()),
      ('Not Found', 404, NotTautulliFailure()),
      ('Bad Gateway', 502, GatewayFailure()),
      ('Web server is down', 521, GatewayFailure()),
    ]) {
      expect(await _failure(await _serve(body, status: status)), failure, reason: '$status $body');
    }
    const loop = 'HTTP/1.1 302 Found\r\nLocation: /\r\nConnection: close\r\nContent-Length: 0\r\n\r\n';
    expect(await _failure(await _serveRaw(loop)), NotTautulliFailure());
  });

  test('any other error keeps what the server said', () async {
    for (final (body, status, detail) in [
      (_apiError('Unable to retrieve metadata.'), 400, 'Unable to retrieve metadata.'),
      // Tautulli before 2.18 sent its own errors with HTTP 200.
      (_apiError('Unable to retrieve metadata.'), 200, 'Unable to retrieve metadata.'),
      ('', 403, 'HTTP 403'),
      (_apiError('No answer from http://10.0.0.2:32400/library'), 400, 'No answer from <host>/library'),
      (_apiError('x' * 201), 400, '${'x' * 200}…'),
    ]) {
      expect(await _failure(await _serve(body, status: status)), ServerFailure(detail));
    }
  });

  test('other pairs of errors report the second one', () async {
    final home = await _unreachable();
    final public = await _serve('Forbidden');
    expect(await _failure(home, secondary: public, primaryActive: false), ConnectionRefusedFailure());
  });

  test('a server that cannot be reached says why', () async {
    expect(await _failure(await _unreachable()), ConnectionRefusedFailure());
    expect(await _failure('no-such-host.invalid'), HostNotFoundFailure());
    expect(await _failure(await _serveRaw('')), ServerUnreachableFailure());
    // Web servers differ in what they do with a TLS handshake on a plain HTTP port.
    expect(await _failure(await _serveRaw('HTTP/1.1 400 Bad Request\r\n\r\n'), protocol: 'https'), TlsFailure());
    expect(await _failure(await _serveRaw(''), protocol: 'https'), TlsFailure());
  });
}
