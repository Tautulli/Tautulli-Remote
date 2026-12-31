import 'dart:io';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../../features/settings/domain/usecases/settings.dart';

/// Downloads pictures for the image cache, each with the custom headers of the server it is on.
class ImageFileService extends HttpFileService {
  final Settings settings;

  ImageFileService(this.settings);

  @override
  Future<FileServiceResponse> get(String url, {Map<String, String>? headers}) async {
    // Every picture address on a Tautulli server is an API address that holds that server's device token. Others, such
    // as plex.tv user pictures, must not receive custom headers.
    final uri = Uri.parse(url);
    final deviceToken = uri.path.endsWith('/api/v2') ? uri.queryParameters['apikey'] : null;
    final server = deviceToken == null
        ? null
        : (await settings.getAllServers()).where((server) => server.deviceToken == deviceToken).firstOrNull;

    return super.get(
      url,
      headers: {
        // The only one of [headers] to keep: the cache adds it, while any others could be another server's.
        HttpHeaders.ifNoneMatchHeader: ?headers?[HttpHeaders.ifNoneMatchHeader],
        if (server != null)
          for (final header in server.customHeaders) header.key: header.value,
      },
    );
  }
}
