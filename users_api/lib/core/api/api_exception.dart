sealed class ApiException implements Exception {
  const ApiException();
}

// no response, can retry
class NoConnectionException extends ApiException {
  const NoConnectionException();
}

// server 5xx, retry may help
class ServerException extends ApiException {
  const ServerException(this.status);
  final int status;
}

// my req was wrong 4xx, retry won't help
class NotFoundException extends ApiException {
  const NotFoundException();
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException();
}

// unread json, bug report
class BadResponseException extends ApiException {
  const BadResponseException([this.detail]);
  final String? detail;
}
