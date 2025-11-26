import 'dart:io';
import '../../../core/helpers/console.dart';
import '../data/account_service.dart';

class AccountsConsole {
  final AccountService _accountService;

  AccountsConsole(this._accountService);

  void showMenu() {
    print('\n=== Accounts Menu ===');
    print('1. solde');
    print('2. Historique');
    print('0. Retour');
    print('Choisissez une option: ');
  }

  Future<void> start() async {
    while (true) {
      showMenu();
      final choice = stdin.readLineSync()?.trim();
      switch (choice) {
        case '1':
          await _balance();
          break;
        case '2':
          await _history();
          break;
        case '0':
          return;
        default:
          print('Option invalide');
      }
    }
  }

  Future<void> _balance() async {
    print('Enter numero compte: ');
    final numeroCompte = stdin.readLineSync()?.trim() ?? '';

    final result = await _accountService.getBalance(numeroCompte);
    if (result.success) {
      Console.success('Solde: ${result.data!.solde} ${result.data!.devise}');
    } else {
      Console.error('Erreur consultation solde: ${result.message!}');
      Console.wait();
    }
  }

  Future<void> _history() async {
    print('Enter numero compte: ');
    final numeroCompte = stdin.readLineSync()?.trim() ?? '';
    print('Enter page (default 1): ');
    final page = int.tryParse(stdin.readLineSync()?.trim() ?? '1') ?? 1;

    final result = await _accountService.getHistory(numeroCompte, page: page);
    if (result.success) {
      Console.success('Historique des transactions:');
      for (final transaction in result.data!.transactions) {
        print('${transaction.type}: ${transaction.amount} FCFA - ${transaction.statut} - Ref: ${transaction.reference}');
        if (transaction.description != null && transaction.description!.isNotEmpty) {
          print('  Description: ${transaction.description}');
        }
      }
      print('Page ${result.data!.pagination.currentPage}/${result.data!.pagination.lastPage} (Total: ${result.data!.pagination.total})');
    } else {
      Console.error('Erreur consultation historique: ${result.message!}');
      Console.wait();
    }
  }
}