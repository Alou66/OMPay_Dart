import 'dart:io';
import '../core/helpers/console.dart';
import '../core/api/token_manager.dart';
import '../features/auth/presentation/auth_console.dart';
import '../features/dashboard/presentation/dashboard_console.dart';

class ConsoleView {
  final TokenManager _tokenManager;
  final AuthConsole _authConsole;
  final DashboardConsole _dashboardConsole;

  ConsoleView(
    this._tokenManager,
    this._authConsole,
    this._dashboardConsole,
  );

  void showAuthMenu() {
    Console.menu('OMPAY Authentification', [
      'S\'inscrire',
      'Se connecter',
      'Quitter'
    ]);
  }

  Future<void> start() async {
    Console.title('Bienvenue sur OMPAY Console');

    while (true) {
      if (_tokenManager.isTokenValid) {
        // User is authenticated, show global menu
        await _dashboardConsole.start();
        // After logout, continue the loop to show auth menu
      } else {
        // User not authenticated, show auth menu
        showAuthMenu();
        print('Choisissez une option: ');
        final choice = stdin.readLineSync()?.trim();
        switch (choice) {
          case '1':
            await _authConsole.register();
            break;
          case '2':
            final loggedIn = await _authConsole.login();
            if (loggedIn) {
              // After successful login, continue to show global menu
              continue;
            }
            break;
          case '0':
            Console.info('Au revoir !');
            return;
          default:
            Console.error('Option invalide');
        }
      }
    }
  }

}