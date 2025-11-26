import 'dart:io';

class Env {
  static String get baseUrl => Platform.environment['API_BASE_URL'] ?? 'http://localhost:8000';
  static String get apiVersion => Platform.environment['API_VERSION'] ?? 'v1';
  static Duration get tokenExpiration => Duration(
    minutes: int.parse(Platform.environment['TOKEN_EXPIRATION_MINUTES'] ?? '60')
  );
}