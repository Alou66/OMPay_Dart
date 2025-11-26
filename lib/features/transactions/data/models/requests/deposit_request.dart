class DepositRequest {
  final double amount;
  final String? description;

  DepositRequest({
    required this.amount,
    this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'description': description,
    };
  }
}