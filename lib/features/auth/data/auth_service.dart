import '../../../core/api/api_service.dart';
import '../../../core/api/token_manager.dart';
import 'models/requests/register_request.dart';
import 'models/requests/login_request.dart';
import 'models/requests/request_otp_request.dart';
import 'models/requests/verify_otp_request.dart';
import 'models/responses/auth_response.dart';

class AuthService {
  final ApiService _apiService;
  final TokenManager _tokenManager;

  AuthService(this._apiService, this._tokenManager);

  Future<ApiResult<void>> register(RegisterRequest request) async {
    final apiResult = await _apiService.post('/auth/register', data: request.toJson());
    if (!apiResult.success) {
      return ApiResult.error(apiResult.message ?? 'Registration failed');
    }
    return ApiResult.success(null);
  }

  Future<ApiResult<AuthResponse>> login(LoginRequest request) async {
    final apiResult = await _apiService.post('/auth/login', data: request.toJson());
    if (!apiResult.success) {
      return ApiResult.error(apiResult.message ?? 'Login failed');
    }
    final response = apiResult.data!;
    final authResponse = AuthResponse.fromJson(response.data);
    await _tokenManager.saveTokens(authResponse.token);
    return ApiResult.success(authResponse);
  }

  Future<ApiResult<String?>> requestOtp(RequestOtpRequest request) async {
      final apiResult = await _apiService.post('/auth/request-otp', data: request.toJson());
      if (!apiResult.success) {
        return ApiResult.error(apiResult.message ?? 'OTP request failed');
      }
  
      // Récupérer l'OTP de debug depuis la réponse
      final responseData = apiResult.data?.data;
      String? debugOtp;
  
      if (responseData != null && responseData['debug_otp'] != null) {
          debugOtp = responseData['debug_otp'] as String;
          print('🔍 [DEBUG MODE] OTP Code: $debugOtp');
      }
  
      return ApiResult.success(debugOtp);
    }


  Future<ApiResult<AuthResponse>> verifyOtp(VerifyOtpRequest request) async {
    final apiResult = await _apiService.post('/auth/verify-otp', data: request.toJson());
    if (!apiResult.success) {
      return ApiResult.error(apiResult.message ?? 'OTP verification failed');
    }
    final response = apiResult.data!;
    final authResponse = AuthResponse.fromJson(response.data);
    await _tokenManager.saveTokens(authResponse.token);
    return ApiResult.success(authResponse);
  }

  Future<void> logout() async {
    await _apiService.post('/ompay/logout');
    await _tokenManager.clearTokens();
  }

  bool get isLoggedIn => _tokenManager.isTokenValid;
}