import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// Serves Plex-style avatars, a white letter on a colored square, at `/<letter>/<rrggbb>.png` on the
/// loopback address, so demo users get pictures that load and tint cards like real ones.
class DemoAvatarServer {
  static Future<String>? _base;

  /// The server's address, starting it on first use.
  static Future<String> get base => _base ??= _start();

  static Future<String> _start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen(_serve);
    return 'http://${server.address.address}:${server.port}';
  }

  static Future<void> _serve(HttpRequest request) async {
    final parts = request.uri.pathSegments;
    final color = parts.length == 2 ? int.tryParse(parts[1].replaceFirst('.png', ''), radix: 16) : null;
    if (color == null || parts[0].isEmpty) {
      request.response.statusCode = HttpStatus.notFound;
    } else {
      request.response.headers.contentType = ContentType('image', 'png');
      request.response.add(await _draw(parts[0].substring(0, 1), Color(0xFF000000 | color)));
    }
    await request.response.close();
  }

  static Future<List<int>> _draw(String letter, Color color) async {
    const size = 256;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..drawColor(color, BlendMode.src);
    final text = TextPainter(
      text: TextSpan(
        text: letter,
        style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: size * 0.5, fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, Offset((size - text.width) / 2, (size - text.height) / 2));
    final image = await recorder.endRecording().toImage(size, size);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    text.dispose();
    return png!.buffer.asUint8List();
  }
}
