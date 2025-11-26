import 'dart:io';
import '../../../core/helpers/console.dart';
import '../data/transaction_service.dart';
import '../data/models/requests/deposit_request.dart';
import '../data/models/requests/withdraw_request.dart';
import '../data/models/requests/transfer_request.dart';
import '../data/models/requests/payment_request.dart';
import '../data/models/responses/transfer_response.dart';

class TransactionsConsole {
  final TransactionService _transactionService;

  TransactionsConsole(this._transactionService);

  void showMenu() {
    print('\n=== Transactions Menu ===');
    print('1. Deposit');
    print('2. Withdraw');
    print('3. Transfer');
    print('4. Payment');
    print('0. Back');
    print('Choose an option: ');
  }

  Future<void> start() async {
    while (true) {
      showMenu();
      final choice = stdin.readLineSync()?.trim();
      switch (choice) {
        case '1':
          await _deposit();
          break;
        case '2':
          await _withdraw();
          break;
        case '3':
          await _transfer();
          break;
        case '4':
          await _payment();
          break;
        case '0':
          return;
        default:
          print('Invalid option');
      }
    }
  }

  Future<void> _deposit() async {
    print('Enter amount: ');
    final amount = double.tryParse(stdin.readLineSync()?.trim() ?? '') ?? 0;
    print('Enter description (optional): ');
    final description = stdin.readLineSync()?.trim();

    final request = DepositRequest(
      amount: amount,
      description: description?.isNotEmpty == true ? description : null,
    );

    final result = await _transactionService.deposit(request);
    if (result.success) {
      Console.success('Dépôt effectué avec succès. Référence: ${result.data!.reference}');
    } else {
      Console.error('Erreur dépôt: ${result.message!}');
      Console.wait();
    }
  }

  Future<void> _withdraw() async {
    print('Enter amount: ');
    final amount = double.tryParse(stdin.readLineSync()?.trim() ?? '') ?? 0;
    print('Enter description (optional): ');
    final description = stdin.readLineSync()?.trim();

    final request = WithdrawRequest(
      amount: amount,
      description: description?.isNotEmpty == true ? description : null,
    );

    final result = await _transactionService.withdraw(request);
    if (result.success) {
      Console.success('Retrait effectué avec succès. Référence: ${result.data!.reference}');
    } else {
      Console.error('Erreur retrait: ${result.message!}');
      Console.wait();
    }
  }

  Future<void> _transfer() async {
    print('Enter recipient telephone: ');
    final recipientTelephone = stdin.readLineSync()?.trim() ?? '';
    print('Enter amount: ');
    final amount = double.tryParse(stdin.readLineSync()?.trim() ?? '') ?? 0;
    print('Enter description (optional): ');
    final description = stdin.readLineSync()?.trim();

    final request = TransferRequest(
      recipientTelephone: recipientTelephone,
      amount: amount,
      description: description?.isNotEmpty == true ? description : null,
    );

    final result = await _transactionService.transfer(request);
    if (result.success) {
      Console.success('Transfert effectué avec succès. Référence: ${result.data!.reference}');
      print('Débit: ${result.data!.debitTransaction.amount} - ${result.data!.debitTransaction.statut}');
      print('Crédit: ${result.data!.creditTransaction.amount} - ${result.data!.creditTransaction.statut}');
    } else {
      Console.error('Erreur transfert: ${result.message!}');
      Console.wait();
    }
  }

  Future<void> _payment() async {
    print('Enter numero ou code: ');
    final numeroOuCode = stdin.readLineSync()?.trim() ?? '';
    print('Enter amount: ');
    final amount = double.tryParse(stdin.readLineSync()?.trim() ?? '') ?? 0;

    final request = PaymentRequest(
      numeroOuCode: numeroOuCode,
      amount: amount,
    );

    final result = await _transactionService.payment(request);
    if (result.success) {
      Console.success('Paiement effectué avec succès. Référence: ${result.data!.reference}');
      print('Débit: ${result.data!.debitTransaction.amount} - ${result.data!.debitTransaction.statut}');
      print('Crédit: ${result.data!.creditTransaction.amount} - ${result.data!.creditTransaction.statut}');
    } else {
      Console.error('Erreur paiement: ${result.message!}');
      Console.wait();
    }
  }
}