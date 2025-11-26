import 'package:test/test.dart';
import 'package:mockito/mockito.dart';
import 'package:ompay_client/core/api/api_service.dart';
import 'package:ompay_client/features/dashboard/data/dashboard_service.dart';

// Generate mocks
class MockApiService extends Mock implements ApiService {}

void main() {
  late DashboardService dashboardService;
  late MockApiService mockApiService;

  setUp(() {
    mockApiService = MockApiService();
    dashboardService = DashboardService(mockApiService);
  });

  group('DashboardService', () {
    test('getDashboard success', () async {
      when(mockApiService.get('/dashboard'))
          .thenAnswer((_) async => ApiResult.success(null));

      final result = await dashboardService.getDashboard();

      expect(result.success, true);
    });

    test('getDashboard failure', () async {
      when(mockApiService.get('/dashboard'))
          .thenAnswer((_) async => ApiResult.error('Dashboard retrieval failed'));

      final result = await dashboardService.getDashboard();

      expect(result.success, false);
      expect(result.message, 'Dashboard retrieval failed');
    });
  });
}