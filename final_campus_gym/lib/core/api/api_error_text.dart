import 'api_exception.dart';

/// The sentence a user sees for each failure.
///
/// Exhaustive switch with no `default`: add a subclass to [ApiException] and
/// this stops compiling until the new case has a message (R6, task 2).
String apiErrorText(ApiException error) => switch (error) {
  NoConnectionException() => "You're offline. Check the connection and retry.",
  UnauthorizedException() => 'Your session has expired. Sign in again.',
  NotFoundException() => 'It is not there any more.',
  ClientErrorException(:final message) => message,
  ServerException(:final statusCode) =>
    'The server is having trouble ($statusCode). Try again in a minute.',
  BadResponseException() => 'The server sent something we could not read.',
};
