import '../../../core/api/api_service.dart';
import 'models/requests/deposit_request.dart';
import 'models/requests/withdraw_request.dart';
import 'models/requests/transfer_request.dart';
import 'models/requests/payment_request.dart';
import 'models/responses/transaction_base_response.dart';
import 'models/responses/transfer_response.dart';

class TransactionService {
  final ApiService _apiService;

  TransactionService(this._apiService);

  Future<ApiResult<TransactionBaseResponse>> deposit(DepositRequest request) async {
    final apiResult = await _apiService.post('/ompay/deposit', data: request.toJson());
    if (!apiResult.success) {
      return ApiResult.error(apiResult.message ?? 'Erreur inconnue');
    }
    final response = apiResult.data!;
    final data = response.data;
    if (data == null || data is! Map<String, dynamic> || data['data'] == null) {
      return ApiResult.error('Format de réponse invalide');
    }
    final model = TransactionBaseResponse.fromJson(data['data']);
    return ApiResult.success(model);
  }

  Future<ApiResult<TransactionBaseResponse>> withdraw(WithdrawRequest request) async {
    final apiResult = await _apiService.post('/ompay/withdraw', data: request.toJson());
    if (!apiResult.success) {
      return ApiResult.error(apiResult.message ?? 'Erreur inconnue');
    }
    final response = apiResult.data!;
    final data = response.data;
    if (data == null || data is! Map<String, dynamic> || data['data'] == null) {
      return ApiResult.error('Format de réponse invalide');
    }
    final model = TransactionBaseResponse.fromJson(data['data']);
    return ApiResult.success(model);
  }

  Future<ApiResult<TransferResponse>> transfer(TransferRequest request) async {
    final apiResult = await _apiService.post('/ompay/transfer', data: request.toJson());
    if (!apiResult.success) {
      return ApiResult.error(apiResult.message ?? 'Erreur inconnue');
    }
    final response = apiResult.data!;
    final data = response.data;
    if (data == null || data is! Map<String, dynamic> || data['data'] == null) {
      return ApiResult.error('Format de réponse invalide');
    }
    final model = TransferResponse.fromJson(data['data']);
    return ApiResult.success(model);
  }

  Future<ApiResult<TransferResponse>> payment(PaymentRequest request) async {
    final apiResult = await _apiService.post('/paiement/marchand', data: request.toJson());
    if (!apiResult.success) {
      return ApiResult.error(apiResult.message ?? 'Erreur inconnue');
    }
    final response = apiResult.data!;
    final data = response.data;
    if (data == null || data is! Map<String, dynamic> || data['data'] == null) {
      return ApiResult.error('Format de réponse invalide');
    }
    final model = TransferResponse.fromJson(data['data']);
    return ApiResult.success(model);
  }
}