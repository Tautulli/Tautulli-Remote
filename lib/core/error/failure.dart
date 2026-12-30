import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  @override
  List<Object> get props => [];

  @override
  String toString() => '$runtimeType';
}

/// Tautulli's API is turned off in its settings.
class ApiDisabledFailure extends Failure {}

/// A 401 response containing 'Authorization Required' was returned. Typically,
/// from missing basic authentication headers.
class AuthorizationRequiredFailure extends Failure {}

/// The API response is missing required information.
class BadApiResponseFailure extends Failure {}

/// The TSL/SSL certificate is expired.
class CertificateExpiredFailure extends Failure {}

/// A failure in verifying the TSL/SSL certificate.
class CertificateVerificationFailure extends Failure {}

// /// Connection details are missing.
// class ConnectionDetailsFailure extends Failure {}

/// Device is not connected to a network.
class ConnectionFailure extends Failure {}

/// Nothing accepted the connection at the server's address and port.
class ConnectionRefusedFailure extends Failure {}

/// Error initalizing the database.
class DatabaseInitFailure extends Failure {}

/// A reverse proxy answered, but it could not get an answer from Tautulli.
class GatewayFailure extends Failure {}

/// A catch-all Failure.
class DeviceIdUnavailableFailure extends Failure {}

class GenericFailure extends Failure {}

/// The name in the server's address could not be looked up.
class HostNotFoundFailure extends Failure {}

/// Required API parameters were missing or null.
class InvalidParamsFailure extends Failure {}

/// Tautulli has responded with the error 'Invalid apikey'.
class InvalidApiKeyFailure extends Failure {}

/// A custom header key or value is not valid HTTP.
class InvalidHeaderFailure extends Failure {}

// /// Error parsing JSON.
// class JsonDecodeFailure extends Failure {}

/// No servers are configured.
class MissingServerFailure extends Failure {}

/// Tautulli refused the connection because no admin password is set.
class NoPasswordFailure extends Failure {}

/// Something other than Tautulli's API answered, such as a login page.
class NotTautulliFailure extends Failure {}

/// The push token could not be determined. Never shown: only automatic registrations fail with this.
class PushTokenUnavailableFailure extends Failure {}

/// The server answered with an error that has no failure of its own.
class ServerFailure extends Failure {
  /// The server's error text, or its status such as `HTTP 403` if it sent none.
  final String detail;

  ServerFailure(this.detail);

  @override
  List<Object> get props => [detail];

  @override
  String toString() => 'ServerFailure ($detail)';
}

/// The device is on a network but could not connect to the server.
class ServerUnreachableFailure extends Failure {}

/// Server min version is not met.
class ServerVersionFailure extends Failure {}

// /// Required settings are missing.
// class SettingsFailure extends Failure {}

// /// Unable to connect to a provided address.
// class SocketFailure extends Failure {}

/// Failed to terminate a stream
class TerminateStreamFailure extends Failure {}

/// Time to connect to a server exceeded.
class TimeoutFailure extends Failure {}

/// The TLS handshake failed for a reason other than the certificate.
class TlsFailure extends Failure {}

// /// URL provided is improperly formatted.
// class UrlFormatFailure extends Failure {}
