import '../../../core/api/api_service.dart';
import 'models/dashboard_response.dart';

class DashboardService {
  final ApiService _apiService;

  DashboardService(this._apiService);

  Future<ApiResult<DashboardResponse>> getDashboard() async {
    final apiResult = await _apiService.get('/dashboard');
    if (!apiResult.success) {
      return ApiResult.error(apiResult.message ?? 'Erreur inconnue');
    }
    final response = apiResult.data!;
    final data = response.data;
    if (data == null || data is! Map<String, dynamic> || data['data'] == null) {
      return ApiResult.error('Format de réponse invalide');
    }
    final model = DashboardResponse.fromJson(data['data']);
    return ApiResult.success(model);
  }
}