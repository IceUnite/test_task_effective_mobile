class ServerRequestException implements Exception {
  final String message;
  ServerRequestException(this.message);
}

class RequestTimeoutException implements Exception {
  final String message;
  RequestTimeoutException(this.message);
}

class NetworkRequestException implements Exception {
  final String message;
  NetworkRequestException(this.message);
}

class GenericRequestException implements Exception {
  final String message;
  GenericRequestException(this.message);
}
