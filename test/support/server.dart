import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// These servers need a file with only `test()` in it: `testWidgets` and `TestWidgetsFlutterBinding` block real requests.

/// Answers each request with the status and body that [answer] returns, and gives the server's `host:port`.
Future<String> serve((int, String) Function(HttpRequest request) answer) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(() => server.close(force: true));
  server.listen((request) {
    final (status, body) = answer(request);
    request.response
      ..statusCode = status
      ..headers.contentType = ContentType.text
      ..write(body)
      ..close();
  });
  return '127.0.0.1:${server.port}';
}

/// Answers every connection with [answer], whatever was asked, and closes it.
Future<String> serveRaw(String answer) async {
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

/// A `host:port` that refuses connections.
Future<String> unreachable() async {
  final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final domain = '127.0.0.1:${socket.port}';
  await socket.close();
  return domain;
}
