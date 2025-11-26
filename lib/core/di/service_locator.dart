import 'package:get_it/get_it.dart';
import '../api/api_service.dart';
import '../api/token_manager.dart';
import '../../features/auth/data/auth_service.dart';
import '../../features/transactions/data/transaction_service.dart';
import '../../features/accounts/data/account_service.dart';
import '../../features/dashboard/data/dashboard_service.dart';
import '../../features/auth/presentation/auth_console.dart';
import '../../features/transactions/presentation/transactions_console.dart';
import '../../features/accounts/presentation/accounts_console.dart';
import '../../features/dashboard/presentation/dashboard_console.dart';
import '../../views/console_view.dart';

final sl = GetIt.instance;

void init() {
  // Core
  sl.registerLazySingleton<TokenManager>(() => TokenManager());
  sl.registerLazySingleton<ApiService>(() => ApiService(sl<TokenManager>()));

  // Services
  sl.registerLazySingleton<AuthService>(() => AuthService(sl<ApiService>(), sl<TokenManager>()));
  sl.registerLazySingleton<TransactionService>(() => TransactionService(sl<ApiService>()));
  sl.registerLazySingleton<AccountService>(() => AccountService(sl<ApiService>()));
  sl.registerLazySingleton<DashboardService>(() => DashboardService(sl<ApiService>()));

  // Views
  sl.registerLazySingleton<AuthConsole>(() => AuthConsole(sl<AuthService>()));
  sl.registerLazySingleton<TransactionsConsole>(() => TransactionsConsole(sl<TransactionService>()));
  sl.registerLazySingleton<AccountsConsole>(() => AccountsConsole(sl<AccountService>()));
  sl.registerLazySingleton<DashboardConsole>(() => DashboardConsole(
    sl<TokenManager>(),
    sl<ApiService>(),
    sl<DashboardService>(),
    sl<TransactionsConsole>(),
    sl<AccountsConsole>(),
  ));
  sl.registerLazySingleton<ConsoleView>(() => ConsoleView(
    sl<TokenManager>(),
    sl<AuthConsole>(),
    sl<DashboardConsole>(),
  ));
}