import 'dart:io';
import '../../../core/helpers/console.dart';
import '../../../core/api/token_manager.dart';
import '../../../core/api/api_service.dart';
import '../data/dashboard_service.dart';
import '../../transactions/presentation/transactions_console.dart';
import '../../accounts/presentation/accounts_console.dart';

class DashboardConsole {
  final TokenManager _tokenManager;
  final ApiService _apiService;
  final DashboardService _dashboardService;
  final TransactionsConsole _transactionsConsole;
  final AccountsConsole _accountsConsole;

  DashboardConsole(
    this._tokenManager,
    this._apiService,
    this._dashboardService,
    this._transactionsConsole,
    this._accountsConsole,
  );

  void showGlobalMenu() {
    Console.menu('OMPAY Dashboard', [
      'Transactions',
      'Comptes',
      'Tableau de bord',
      'Déconnexion'
    ]);
  }

  Future<void> start() async {
    while (true) {
      showGlobalMenu();
      print('Choisissez une option: ');
      final choice = stdin.readLineSync()?.trim();
      switch (choice) {
        case '1':
          await _transactionsConsole.start();
          break;
        case '2':
          await _accountsConsole.start();
          break;
        case '3':
          await showDashboard();
          break;
        case '4':
          await _logout();
          return; // Return to auth menu
        default:
          Console.error('Option invalide');
      }
    }
  }

  Future<void> showDashboard() async {
    final result = await Console.withLoader('Chargement du tableau de bord...', () => _dashboardService.getDashboard());
    if (result.success) {
      Console.title('Tableau de bord');
      print('Utilisateur: ${result.data!.user.prenom} ${result.data!.user.nom}');
      if (result.data!.compte != null) {
        final compte = result.data!.compte!;
        print('Compte: ${compte.numeroCompte} - Solde: ${compte.solde} ${compte.devise}');
        print('Type de compte: ${compte.type}');
        if (compte.type == 'marchand' && compte.codeMarchand != null) {
          print('Code marchand: ${compte.codeMarchand}');
        }
      }
      Console.separator();
      print('Transactions récentes:');
      for (final transaction in result.data!.transactions.take(5)) {
        print('- ${transaction.type}: ${transaction.amount} - ${transaction.statut}');
      }
      Console.wait();
    } else {
      Console.error('Erreur chargement tableau de bord: ${result.message ?? 'Erreur inconnue'}');
      Console.wait();
    }
  }

  Future<void> _logout() async {
    await _apiService.post('/ompay/logout');
    await _tokenManager.clearTokens();
    Console.success('Déconnexion réussie');
  }
}