class Transaction {
  final int id;
  final String type;
  final double amount;
  final String statut;
  final DateTime dateOperation;
  final String? description;
  final String reference;

  Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.statut,
    required this.dateOperation,
    this.description,
    required this.reference,
  });

  factory Transaction.fromJson(dynamic json) {
    if (json == null || json is! Map<String, dynamic>) {
      throw Exception('Invalid transaction data');
    }
    return Transaction(
      id: json['id'] != null ? (json['id'] is int ? json['id'] : int.parse(json['id'].toString())) : 0,
      type: json['type'] ?? 'unknown',
      amount: json['montant'] != null ? (json['montant'] is num ? (json['montant'] as num).toDouble() : double.parse(json['montant'].toString())) : 0.0,
      statut: json['statut'] ?? 'unknown',
      dateOperation: json['date_operation'] != null ? DateTime.parse(json['date_operation']) : DateTime.now(),
      description: json['description'],
      reference: json['reference'] ?? 'unknown',
    );
  }
}

class TransactionList {
  final String type;
  final double amount;
  final String statut;
  final String? description;
  final String reference;

  TransactionList({
    required this.type,
    required this.amount,
    required this.statut,
    this.description,
    required this.reference,
  });

  factory TransactionList.fromJson(dynamic json) {
    if (json == null || json is! Map<String, dynamic>) {
      throw Exception('Invalid transaction list data');
    }
    return TransactionList(
      type: json['type'] ?? 'unknown',
      amount: json['montant'] != null ? (json['montant'] is num ? (json['montant'] as num).toDouble() : double.parse(json['montant'].toString())) : 0.0,
      statut: json['statut'] ?? 'unknown',
      description: json['description'],
      reference: json['reference'] ?? 'unknown',
    );
  }
}

class TransactionBaseResponse {
  final Transaction transaction;
  final String reference;

  TransactionBaseResponse({
    required this.transaction,
    required this.reference,
  });

  factory TransactionBaseResponse.fromJson(dynamic json) {
    if (json == null || json is! Map<String, dynamic>) {
      throw Exception('Invalid transaction response');
    }
    return TransactionBaseResponse(
      transaction: Transaction.fromJson(json['transaction']),
      reference: json['reference'],
    );
  }
}