import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as path;

class TokenManager {
  String? _accessToken;
  String? _refreshToken;
  DateTime? _tokenExpiry;

  static const String _tokenFile = 'tokens.json';

  Future<void> saveTokens(String accessToken, [String? refreshToken]) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    _tokenExpiry = DateTime.now().add(Duration(minutes: 60)); // Expire après 60 minutes

    final tokens = {
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'expiry': _tokenExpiry?.toIso8601String(),
    };

    final filePath = _getTokenFilePath();
    final file = File(filePath);
    final dir = Directory(path.dirname(filePath));
    await dir.create(recursive: true);
    await file.writeAsString(jsonEncode(tokens));
  }

  Future<void> loadTokens() async {
    final file = File(_getTokenFilePath());
    if (await file.exists()) {
      final content = await file.readAsString();
      final tokens = jsonDecode(content) as Map<String, dynamic>;
      _accessToken = tokens['access_token'];
      _refreshToken = tokens['refresh_token'];
      if (tokens['expiry'] != null) {
        _tokenExpiry = DateTime.parse(tokens['expiry']);
      }
    }
  }

  String? get accessToken => _accessToken;

  String? get refreshToken => _refreshToken;

  bool get isTokenValid => _accessToken != null && (_tokenExpiry?.isAfter(DateTime.now()) ?? false);

  Future<void> clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
    _tokenExpiry = null;

    final file = File(_getTokenFilePath());
    if (await file.exists()) {
      await file.delete();
    }
  }

  String _getTokenFilePath() {
    final home = Platform.environment['HOME'] ?? '.';
    return path.join(home, '.ompay', _tokenFile);
  }
}