import 'transaction_base_response.dart';

class TransferResponse {
  final Transaction debitTransaction;
  final Transaction creditTransaction;
  final String reference;

  TransferResponse({
    required this.debitTransaction,
    required this.creditTransaction,
    required this.reference,
  });

  factory TransferResponse.fromJson(dynamic json) {
    if (json == null || json is! Map<String, dynamic>) {
      throw Exception('Invalid transfer data');
    }
    return TransferResponse(
      debitTransaction: Transaction.fromJson(json['debit_transaction']),
      creditTransaction: Transaction.fromJson(json['credit_transaction']),
      reference: json['reference'],
    );
  }
}