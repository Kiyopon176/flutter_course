/// Everything that can go wrong between the app and a server.
///
/// `sealed`: a `switch` over an [ApiException] must name every subclass, so
/// adding one (say, 429) breaks the build until every screen handles it.
/// That is also why the subclasses share this one library (R6).
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// No network, DNS failure, socket closed, or no answer within the timeout.
final class NoConnectionException extends ApiException {
  const NoConnectionException([super.message = 'no connection']);
}

/// 401 / 403: the token is missing, expired or not enough.
final class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'unauthorized']);
}

/// 404: the resource is not there.
final class NotFoundException extends ApiException {
  const NotFoundException([super.message = 'not found']);
}

/// Any other 4xx: the server rejected what we sent. [message] is the
/// server's own explanation when it gave one ("Invalid credentials").
final class ClientErrorException extends ApiException {
  const ClientErrorException(this.statusCode, super.message);

  final int statusCode;
}

/// 5xx: the server broke.
final class ServerException extends ApiException {
  const ServerException(this.statusCode) : super('server error $statusCode');

  final int statusCode;
}

/// The server answered, but not with what the contract promised: not JSON,
/// a wrong type in a field, an unexpected success status.
final class BadResponseException extends ApiException {
  const BadResponseException(super.message);
}
