class ServerException implements Exception {
  ServerException(this.message);

  final String message;
}

class NotFoundException implements Exception {
  NotFoundException(this.message);

  final String message;
}

class ValidationException implements Exception {
  ValidationException(this.message);

  final String message;
}

class NetworkException implements Exception {
  NetworkException(this.message);

  final String message;
}
