sealed class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

class NetworkException extends ApiException {
  const NetworkException()
      : super('Sin conexión a internet. Los datos se guardaron en modo offline.');
}

class TimeoutException extends ApiException {
  const TimeoutException()
      : super('Tiempo de espera agotado al conectar con el servidor.');
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException()
      : super('Sesión expirada o token inválido (401). Vuelve a iniciar sesión.');
}

class ServerException extends ApiException {
  final int statusCode;
  const ServerException(this.statusCode, String message) : super(message);
}

class ParseException extends ApiException {
  const ParseException(String details)
      : super('Error al procesar la respuesta JSON: $details');
}