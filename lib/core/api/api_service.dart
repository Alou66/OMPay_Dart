import 'package:dio/dio.dart';
import 'token_manager.dart';
import '../config/env.dart';
import '../helpers/dio_exceptions.dart';

class ApiResult<T> {
  final bool success;
  final T? data;
  final String? message;

  ApiResult.success(this.data)
      : success = true,
        message = null;

  ApiResult.error(this.message)
      : success = false,
        data = null;
}

class ApiService {
  final Dio _dio;
  final TokenManager _tokenManager;

  ApiService(this._tokenManager) : _dio = Dio() {
    _dio.options.baseUrl = '${Env.baseUrl}/api/${Env.apiVersion}';
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_tokenManager.accessToken != null) {
          options.headers['Authorization'] = 'Bearer ${_tokenManager.accessToken}';
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) async {
        if (e.response?.statusCode == 401) {
          // Try refresh or clear
          await _tokenManager.clearTokens();
        }
        // Let the method handle the error
        return handler.next(e);
      },
    ));
  }

  Future<ApiResult<Response>> get(String path, {Map<String, dynamic>? queryParameters}) async {
    return _withRetry(() async {
      final response = await _dio.get(path, queryParameters: queryParameters);
      return ApiResult.success(response);
    });
  }

  Future<ApiResult<Response>> post(String path, {dynamic data}) async {
    return _withRetry(() async {
      final response = await _dio.post(path, data: data);
      return ApiResult.success(response);
    });
  }

  Future<ApiResult<Response>> _withRetry(Future<ApiResult<Response>> Function() operation) async {
    const maxRetries = 3;
    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        return await operation();
      } on DioException catch (e) {
        final message = _parseErrorMessage(e);
        // Retry only for network errors, not for bad responses (4xx/5xx)
        if (attempt < maxRetries && (e.type == DioExceptionType.connectionTimeout ||
                                     e.type == DioExceptionType.receiveTimeout ||
                                     e.type == DioExceptionType.sendTimeout ||
                                     e.type == DioExceptionType.unknown)) {
          print('🔄 Tentative ${attempt + 1}/$maxRetries dans 2 secondes...');
          await Future.delayed(Duration(seconds: 2));
          continue;
        }
        return ApiResult.error(message);
      }
    }
    return ApiResult.error('Échec après $maxRetries tentatives');
  }

  Future<ApiResult<Response>> put(String path, {dynamic data}) async {
    return _withRetry(() async {
      final response = await _dio.put(path, data: data);
      return ApiResult.success(response);
    });
  }

  Future<ApiResult<Response>> delete(String path) async {
    return _withRetry(() async {
      final response = await _dio.delete(path);
      return ApiResult.success(response);
    });
  }

  String _parseErrorMessage(DioException e) {
    if (e.response?.data != null && e.response!.data is Map<String, dynamic>) {
      final data = e.response!.data as Map<String, dynamic>;
      if (data.containsKey('message')) {
        return data['message'];
      }
      if (data.containsKey('errors') && data['errors'] is Map<String, dynamic>) {
        final errors = data['errors'] as Map<String, dynamic>;
        final errorMessages = <String>[];
        errors.forEach((field, messages) {
          if (messages is List) {
            errorMessages.addAll(messages.map((msg) => '$field: $msg'));
          } else {
            errorMessages.add('$field: $messages');
          }
        });
        return errorMessages.join('\n');
      }
    }
    return DioExceptions.fromDioError(e).message;
  }
}