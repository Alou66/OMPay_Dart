import 'package:dio/dio.dart';

class DioExceptions implements Exception {
  late String message;

  DioExceptions.fromDioError(DioException dioError) {
    switch (dioError.type) {
      case DioExceptionType.cancel:
        message = "Request to API server was cancelled";
        break;
      case DioExceptionType.connectionTimeout:
        message = "Connection timeout with API server";
        break;
      case DioExceptionType.receiveTimeout:
        message = "Receive timeout in connection with API server";
        break;
      case DioExceptionType.badResponse:
        message = _handleError(dioError.response?.statusCode, dioError.response?.data);
        break;
      case DioExceptionType.sendTimeout:
        message = "Send timeout in connection with API server";
        break;
      case DioExceptionType.unknown:
        if (dioError.message?.contains("SocketException") == true) {
          message = 'No Internet';
          break;
        }
        message = "Unexpected error occurred";
        break;
      default:
        message = "Something went wrong";
        break;
    }
  }

  String _handleError(int? statusCode, dynamic error) {
    switch (statusCode) {
      case 400:
        return 'Bad request';
      case 401:
        return 'Unauthorized: Please login again';
      case 403:
        return 'Forbidden: Access denied';
      case 404:
        return 'Not found';
      case 422:
        return _parseValidationErrors(error);
      case 429:
        return 'Too many requests: Please wait';
      case 500:
        return 'Internal server error';
      default:
        return 'Oops something went wrong';
    }
  }

  String _parseValidationErrors(dynamic error) {
    if (error is Map && error.containsKey('errors')) {
      final errors = error['errors'] as Map;
      final messages = <String>[];
      errors.forEach((key, value) {
        if (value is List) {
          messages.addAll(value.map((e) => '$key: $e'));
        }
      });
      return messages.join('\n');
    }
    return 'Validation error';
  }

  @override
  String toString() => message;
}