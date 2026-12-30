import 'dart:async';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:tautulli/tautulli.dart' as pkg;

import '../../dependency_injection.dart' as di;
import '../../features/logging/domain/usecases/logging.dart';
import '../../translations/locale_keys.g.dart';
import '../error/exception.dart';
import '../error/failure.dart';
import '../requirements/tautulli_version.dart';
import 'redaction_helper.dart';

class FailureHelper {
  static const _apiDisabled = 'API not enabled';

  /// The package's texts for an HTTP 200 without a Tautulli response in it. Before 2.18, Tautulli sent its own errors
  /// with HTTP 200 too, and those have Tautulli's text instead.
  static final _notTautulli = RegExp('^(Response is not valid JSON|Expected JSON object|Response missing)');

  /// Whether [exception] is Tautulli (2.19.0 and newer) refusing a client outside its local
  /// network because no admin password is set.
  static bool isNoPasswordRefusal(Object exception) =>
      exception is pkg.TautulliServerException &&
      exception.statusCode == 403 &&
      (exception.message?.contains('no password is set') ?? false);

  /// Whether [exception] is an answer from Tautulli itself, not from the network or something in front of Tautulli.
  static bool isFromTautulli(Object exception) =>
      exception is pkg.TautulliInvalidApiKeyException ||
      exception is pkg.TautulliTerminateStreamException ||
      exception is pkg.TautulliVersionException ||
      exception is pkg.TautulliException && exception.message == _apiDisabled ||
      isNoPasswordRefusal(exception);

  /// Map `Exception` to corresponding `Failure`.
  ///
  /// Unknown exceptions will map to `GenericFailure`.
  static Failure castToFailure(dynamic exception) {
    switch (exception) {
      // --- Package exceptions (new TautulliConnectionAdapter-based datasources) ---
      case pkg.TautulliException(message: _apiDisabled):
        return ApiDisabledFailure();
      case pkg.TautulliAuthException _:
        return AuthorizationRequiredFailure();
      case pkg.TautulliBadResponseException(:final message?) when _notTautulli.hasMatch(message):
        return NotTautulliFailure();
      case pkg.TautulliBadResponseException(:final message?):
        return _serverFailure(message);
      case pkg.TautulliBadResponseException _:
        return BadApiResponseFailure();
      case pkg.TautulliCertExpiredException _:
        return CertificateExpiredFailure();
      case pkg.TautulliCertVerificationException _:
        return CertificateVerificationFailure();
      case pkg.TautulliRedirectException _:
        return NotTautulliFailure();
      // The package only passes on the text of these errors, not the cause.
      case pkg.TautulliConnectionException(:final message?) when message.contains('Failed host lookup'):
        return HostNotFoundFailure();
      case pkg.TautulliConnectionException(:final message?) when message.contains('Connection refused'):
        return ConnectionRefusedFailure();
      case pkg.TautulliConnectionException(:final message?) when message.toLowerCase().contains('handshake'):
        return TlsFailure();
      case pkg.TautulliConnectionException _:
        return ServerUnreachableFailure();
      case pkg.TautulliInvalidApiKeyException _:
        return InvalidApiKeyFailure();
      case pkg.TautulliServerException _ when isNoPasswordRefusal(exception):
        return NoPasswordFailure();
      case pkg.TautulliServerException(statusCode: 404):
        return NotTautulliFailure();
      // Cloudflare uses 520 to 530.
      case pkg.TautulliServerException(statusCode: final code?)
          when code >= 502 && code <= 504 || code >= 520 && code <= 530:
        return GatewayFailure();
      case pkg.TautulliServerException(:final message, :final statusCode):
        return _serverFailure(message ?? 'HTTP $statusCode');
      case pkg.TautulliTerminateStreamException _:
        return TerminateStreamFailure();
      case pkg.TautulliTimeoutException _:
        return TimeoutFailure();
      case pkg.TautulliVersionException _:
        return ServerVersionFailure();
      case pkg.TautulliProtocolException _:
        return ServerUnreachableFailure();
      // --- Legacy app exceptions (datasources not yet migrated to the adapter) ---
      case AuthorizationRequiredException _:
        return AuthorizationRequiredFailure();
      case BadApiResponseException _:
        return BadApiResponseFailure();
      case CertificateExpiredException _:
        return CertificateExpiredFailure();
      case CertificateVerificationException _:
        return CertificateVerificationFailure();
      // case ConnectionDetailsException _:
      //   return ConnectionDetailsFailure();
      case DatabaseInitException _:
        return DatabaseInitFailure();
      case DeviceIdUnavailableException _:
        return DeviceIdUnavailableFailure();
      case InvalidApiKeyException _:
        return InvalidApiKeyFailure();
      case InvalidHeaderException _:
        return InvalidHeaderFailure();
      // case JsonDecodeException _:
      //   return JsonDecodeFailure();
      case ServerNotFoundException _:
        // No server matched the tautulliId (row deleted / active id went stale
        // while a fetch was in flight). Expected + handled — map it so it no
        // longer falls through to the default Crashlytics recorder.
        return MissingServerFailure();
      case ServerVersionException _:
        return ServerVersionFailure();
      case PushTokenUnavailableException _:
        return PushTokenUnavailableFailure();
      // case SettingsException _:
      //   return SettingsFailure();
      // Network I/O failures from datasources still using package:http / dart:io
      // directly (e.g. Announcements). Expected + handled — map to a connection
      // failure instead of recording them as Crashlytics noise.
      case http.ClientException _:
        return ConnectionFailure();
      case SocketException _:
        return ConnectionFailure();
      // Covers HandshakeException and CertificateException. Server calls never get here: the
      // adapter and package map their TLS errors first, so this is only the tautulli.com fetch.
      case TlsException _:
        return ConnectionFailure();
      case TerminateStreamException _:
        return TerminateStreamFailure();
      case TimeoutException _:
        return TimeoutFailure();
      default:
        // Redacted because an unmapped exception often embeds the request URI,
        // carrying the user's server address and API key into Crashlytics and
        // the exportable log.
        final safeException = redactSensitive(exception.toString());
        di.sl<Logging>().error(
          'FailureMapper :: Unable to map [$safeException] to a specific failure',
        );
        // Only an Error keeps the stack trace of where it was thrown.
        final stack = exception is Error ? exception.stackTrace : null;
        FirebaseCrashlytics.instance.recordError(safeException, stack ?? StackTrace.current, fatal: false);
        return GenericFailure();
    }
  }

  /// Redacted because the failure is written to the exportable log. An unknown command lists every command there is.
  static ServerFailure _serverFailure(String text) {
    final detail = redactSensitive(text).characters;
    return ServerFailure(detail.length > 200 ? '${detail.take(200)}…' : '$detail');
  }

  static String mapFailureToMessage(Failure failure) => mapFailureToMessageKey(failure).tr();

  /// The key of the failure's message, which is also the ID of its heading in the docs.
  static String mapFailureToMessageKey(Failure failure) {
    switch (failure) {
      case ApiDisabledFailure _:
        return LocaleKeys.error_message_api_disabled;
      case AuthorizationRequiredFailure _:
        return LocaleKeys.error_message_server;
      case BadApiResponseFailure _:
        return LocaleKeys.error_message_bad_api_response;
      case CertificateExpiredFailure _:
        return LocaleKeys.error_message_certificate_expired;
      case CertificateVerificationFailure _:
        return LocaleKeys.error_message_certificate_verification;
      // case ConnectionDetailsFailure _:
      //   return settingsMessage;
      case ConnectionFailure _:
        return LocaleKeys.error_message_connection;
      case ConnectionRefusedFailure _:
        return LocaleKeys.error_message_connection_refused;
      case DatabaseInitFailure _:
        return LocaleKeys.error_message_database_init;
      case DeviceIdUnavailableFailure _:
        return LocaleKeys.error_message_device_id_unavailable;
      case GatewayFailure _:
        return LocaleKeys.error_message_gateway;
      case HostNotFoundFailure _:
        return LocaleKeys.error_message_host_not_found;
      case InvalidApiKeyFailure _:
        return LocaleKeys.error_message_invalid_api_key;
      case InvalidHeaderFailure _:
        return LocaleKeys.error_message_invalid_header;
      case InvalidParamsFailure _:
        return LocaleKeys.error_message_invalid_params;
      // case JsonDecodeFailure _:
      //   return jsonMessage;
      case MissingServerFailure _:
        return LocaleKeys.error_message_no_servers;
      case NoPasswordFailure _:
        return LocaleKeys.error_message_no_password;
      case NotTautulliFailure _:
        return LocaleKeys.error_message_not_tautulli;
      case ServerFailure _:
        return LocaleKeys.error_message_server_error;
      case ServerUnreachableFailure _:
        return LocaleKeys.error_message_server_unreachable;
      case ServerVersionFailure _:
        return LocaleKeys.error_message_server_version;
      case PushTokenUnavailableFailure _:
        return LocaleKeys.error_message_push_token_unavailable;
      // case SettingsFailure _:
      //   return settingsMessage;
      // case SocketFailure _:
      //   return socketMessage;
      case TerminateStreamFailure _:
        return LocaleKeys.error_message_terminate_stream_failed;
      case TimeoutFailure _:
        return LocaleKeys.error_message_timeout;
      case TlsFailure _:
        return LocaleKeys.error_message_tls;
      case GenericFailure _:
      default:
        return LocaleKeys.error_message_generic;
    }
  }

  static String mapFailureToSuggestion(Failure failure) {
    switch (failure) {
      case ApiDisabledFailure _:
        return LocaleKeys.error_suggestion_api_disabled.tr();
      case AuthorizationRequiredFailure _:
        return LocaleKeys.error_suggestion_authorization_required.tr();
      case BadApiResponseFailure _:
        return LocaleKeys.error_suggestion_bad_api_response.tr();
      case CertificateExpiredFailure _:
        return LocaleKeys.error_suggestion_certificate_expired.tr();
      case CertificateVerificationFailure _:
        return LocaleKeys.error_suggestion_certificate_verification.tr();
      // case ConnectionDetailsFailure _:
      //   return checkServerSettingsSuggestion;
      case ConnectionFailure _:
        return LocaleKeys.error_suggestion_connection.tr();
      case ConnectionRefusedFailure _:
        return LocaleKeys.error_suggestion_connection_refused.tr();
      case DatabaseInitFailure _:
        return LocaleKeys.error_suggestion_generic.tr();
      case DeviceIdUnavailableFailure _:
        return LocaleKeys.error_suggestion_device_id_unavailable.tr();
      case GatewayFailure _:
        return LocaleKeys.error_suggestion_gateway.tr();
      case HostNotFoundFailure _:
        return LocaleKeys.error_suggestion_host_not_found.tr();
      case InvalidApiKeyFailure _:
        return LocaleKeys.error_suggestion_invalid_api_key.tr();
      case InvalidHeaderFailure _:
        return LocaleKeys.error_suggestion_invalid_header.tr();
      case InvalidParamsFailure _:
        return '';
      // case JsonDecodeFailure _:
      //   return checkConnectionAddressSuggestion;
      case MissingServerFailure _:
        return LocaleKeys.error_suggestion_register_server.tr();
      case NoPasswordFailure _:
        return LocaleKeys.error_suggestion_no_password.tr();
      case NotTautulliFailure _:
        return LocaleKeys.error_suggestion_not_tautulli.tr();
      case ServerFailure(:final detail):
        return [
          LocaleKeys.error_suggestion_server_error.tr(args: [detail]),
          if (detail.startsWith('HTTP ')) LocaleKeys.error_suggestion_check_server_settings.tr(),
        ].join('\n');
      case ServerUnreachableFailure _:
        return LocaleKeys.error_suggestion_server_unreachable.tr();
      case ServerVersionFailure _:
        return LocaleKeys.error_suggestion_server_version.tr(
          args: [MinimumVersion.tautulliServer.toString()],
        );
      case PushTokenUnavailableFailure _:
        return LocaleKeys.error_suggestion_push_token_unavailable.tr();
      // case SettingsFailure _:
      //   return checkServerSettingsSuggestion;
      // case SocketFailure _:
      //   return checkConnectionAddressSuggestion;
      case TerminateStreamFailure _:
        return LocaleKeys.error_suggestion_terminate_stream_failed.tr();
      case TimeoutFailure _:
        return LocaleKeys.error_suggestion_plex_connection.tr();
      case TlsFailure _:
        return LocaleKeys.error_suggestion_tls.tr();
      case GenericFailure _:
      default:
        return LocaleKeys.error_suggestion_generic.tr();
    }
  }
}
