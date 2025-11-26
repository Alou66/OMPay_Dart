import 'package:test/test.dart';
import 'package:mockito/mockito.dart';
import 'package:ompay_client/core/api/api_service.dart';
import 'package:ompay_client/features/transactions/data/transaction_service.dart';
import 'package:ompay_client/features/transactions/data/models/requests/deposit_request.dart';
import 'package:ompay_client/features/transactions/data/models/requests/withdraw_request.dart';
import 'package:ompay_client/features/transactions/data/models/requests/transfer_request.dart';
import 'package:ompay_client/features/transactions/data/models/requests/payment_request.dart';
import 'package:ompay_client/features/transactions/data/models/responses/transaction_base_response.dart';
import 'package:ompay_client/features/transactions/data/models/responses/transfer_response.dart';

// Generate mocks
class MockApiService extends Mock implements ApiService {}

void main() {
  late TransactionService transactionService;
  late MockApiService mockApiService;

  setUp(() {
    mockApiService = MockApiService();
    transactionService = TransactionService(mockApiService);
  });

  group('TransactionService', () {
    test('deposit success', () async {
      final request = DepositRequest(amount: 100.0, description: 'Test deposit');

      // Mock successful response
      when(mockApiService.post('/ompay/deposit', data: request.toJson()))
          .thenAnswer((_) async => ApiResult.success(null)); // Simplified

      final result = await transactionService.deposit(request);

      expect(result.success, true);
    });

    test('deposit failure', () async {
      final request = DepositRequest(amount: 100.0, description: 'Test deposit');

      when(mockApiService.post('/ompay/deposit', data: request.toJson()))
          .thenAnswer((_) async => ApiResult.error('Deposit failed'));

      final result = await transactionService.deposit(request);

      expect(result.success, false);
      expect(result.message, 'Deposit failed');
    });

    test('withdraw success', () async {
      final request = WithdrawRequest(amount: 50.0, description: 'Test withdraw');

      when(mockApiService.post('/ompay/withdraw', data: request.toJson()))
          .thenAnswer((_) async => ApiResult.success(null));

      final result = await transactionService.withdraw(request);

      expect(result.success, true);
    });

    test('withdraw failure', () async {
      final request = WithdrawRequest(amount: 50.0, description: 'Test withdraw');

      when(mockApiService.post('/ompay/withdraw', data: request.toJson()))
          .thenAnswer((_) async => ApiResult.error('Withdraw failed'));

      final result = await transactionService.withdraw(request);

      expect(result.success, false);
      expect(result.message, 'Withdraw failed');
    });

    test('transfer success', () async {
      final request = TransferRequest(
        recipientTelephone: '771234567',
        amount: 200.0,
        description: 'Test transfer',
      );

      when(mockApiService.post('/ompay/transfer', data: request.toJson()))
          .thenAnswer((_) async => ApiResult.success(null));

      final result = await transactionService.transfer(request);

      expect(result.success, true);
    });

    test('transfer failure', () async {
      final request = TransferRequest(
        recipientTelephone: '771234567',
        amount: 200.0,
        description: 'Test transfer',
      );

      when(mockApiService.post('/ompay/transfer', data: request.toJson()))
          .thenAnswer((_) async => ApiResult.error('Transfer failed'));

      final result = await transactionService.transfer(request);

      expect(result.success, false);
      expect(result.message, 'Transfer failed');
    });

    test('payment success', () async {
      final request = PaymentRequest(
        numeroOuCode: '123456',
        amount: 150.0,
      );

      when(mockApiService.post('/paiement/marchand', data: request.toJson()))
          .thenAnswer((_) async => ApiResult.success(null));

      final result = await transactionService.payment(request);

      expect(result.success, true);
    });

    test('payment failure', () async {
      final request = PaymentRequest(
        numeroOuCode: '123456',
        amount: 150.0,
      );

      when(mockApiService.post('/paiement/marchand', data: request.toJson()))
          .thenAnswer((_) async => ApiResult.error('Payment failed'));

      final result = await transactionService.payment(request);

      expect(result.success, false);
      expect(result.message, 'Payment failed');
    });
  });
}