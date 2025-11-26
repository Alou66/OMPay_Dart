import 'package:test/test.dart';
import 'package:mockito/mockito.dart';
import 'package:ompay_client/core/api/api_service.dart';
import 'package:ompay_client/features/accounts/data/account_service.dart';

// Generate mocks
class MockApiService extends Mock implements ApiService {}

void main() {
  late AccountService accountService;
  late MockApiService mockApiService;

  setUp(() {
    mockApiService = MockApiService();
    accountService = AccountService(mockApiService);
  });

  group('AccountService', () {
    test('getBalance success', () async {
      const numeroCompte = '123456789';

      when(mockApiService.get('/ompay/balance/$numeroCompte'))
          .thenAnswer((_) async => ApiResult.success(null));

      final result = await accountService.getBalance(numeroCompte);

      expect(result.success, true);
    });

    test('getBalance failure', () async {
      const numeroCompte = '123456789';

      when(mockApiService.get('/ompay/balance/$numeroCompte'))
          .thenAnswer((_) async => ApiResult.error('Balance retrieval failed'));

      final result = await accountService.getBalance(numeroCompte);

      expect(result.success, false);
      expect(result.message, 'Balance retrieval failed');
    });

    test('getHistory success', () async {
      const numeroCompte = '123456789';
      const page = 1;

      when(mockApiService.get('/ompay/transactions/$numeroCompte', queryParameters: {'page': page}))
          .thenAnswer((_) async => ApiResult.success(null));

      final result = await accountService.getHistory(numeroCompte, page: page);

      expect(result.success, true);
    });

    test('getHistory failure', () async {
      const numeroCompte = '123456789';
      const page = 1;

      when(mockApiService.get('/ompay/transactions/$numeroCompte', queryParameters: {'page': page}))
          .thenAnswer((_) async => ApiResult.error('History retrieval failed'));

      final result = await accountService.getHistory(numeroCompte, page: page);

      expect(result.success, false);
      expect(result.message, 'History retrieval failed');
    });
  });
}