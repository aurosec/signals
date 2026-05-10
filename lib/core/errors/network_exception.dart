import 'package:dio/dio.dart';

class NetworkException implements Exception {
  final String message;
  final String? code;
  final int? statusCode;

  NetworkException({
    required this.message,
    this.code,
    this.statusCode,
  });

  factory NetworkException.fromDioError(DioException error) {
    if (error.response?.data != null && error.response?.data is Map) {
      final data = error.response?.data as Map<String, dynamic>;
      
      final rawMessage = data['message'];
      String parsedMessage = 'Error desconocido';
      if (rawMessage is String) {
        parsedMessage = rawMessage;
      } else if (rawMessage is List) {
        parsedMessage = rawMessage.join(', ');
      }

      return NetworkException(
        message: parsedMessage,
        code: data['code'],
        statusCode: data['statusCode'] ?? error.response?.statusCode,
      );
    }

    return NetworkException(
      message: _mapDioErrorToMessage(error),
      statusCode: error.response?.statusCode,
    );
  }

  static String _mapDioErrorToMessage(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Tiempo de espera agotado';
      case DioExceptionType.badResponse:
        return 'Respuesta inválida del servidor';
      case DioExceptionType.cancel:
        return 'Petición cancelada';
      case DioExceptionType.connectionError:
        return 'Error de conexión a internet';
      default:
        return 'Ha ocurrido un error inesperado';
    }
  }

  @override
  String toString() => 'NetworkException: $message (Code: $code, Status: $statusCode)';
}
