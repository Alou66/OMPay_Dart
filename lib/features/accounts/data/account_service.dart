import '../../../core/api/api_service.dart';
import 'models/balance_response.dart';
import 'models/history_response.dart';

class AccountService {
  final ApiService _apiService;

  AccountService(this._apiService);

  Future<ApiResult<BalanceResponse>> getBalance(String numeroCompte) async {
    final apiResult = await _apiService.get('/ompay/balance/$numeroCompte');
    if (!apiResult.success) {
      return ApiResult.error(apiResult.message ?? 'Erreur inconnue');
    }
    final response = apiResult.data!;
    final data = response.data;
    if (data == null || data is! Map<String, dynamic> || data['data'] == null) {
      return ApiResult.error('Format de réponse invalide');
    }
    final model = BalanceResponse.fromJson(data['data']);
    return ApiResult.success(model);
  }

  Future<ApiResult<HistoryResponse>> getHistory(String numeroCompte, {int page = 1}) async {
    final apiResult = await _apiService.get('/ompay/transactions/$numeroCompte', queryParameters: {'page': page});
    if (!apiResult.success) {
      return ApiResult.error(apiResult.message ?? 'Erreur inconnue');
    }
    final response = apiResult.data!;
    final data = response.data;
    if (data == null || data is! Map<String, dynamic> || data['data'] == null) {
      return ApiResult.error('Format de réponse invalide');
    }
    // Since backend returns array directly, wrap it in expected format
    final transactions = data['data'];
    if (transactions is! List) {
      return ApiResult.error('Données d\'historique invalides');
    }
    final wrappedData = {
      'data': transactions,
      'current_page': 1,
      'per_page': transactions.length,
      'total': transactions.length,
      'last_page': 1,
    };
    final model = HistoryResponse.fromJson(wrappedData);
    return ApiResult.success(model);
  }
}