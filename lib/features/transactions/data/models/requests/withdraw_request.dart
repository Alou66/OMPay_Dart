class WithdrawRequest {
  final double amount;
  final String? description;

  WithdrawRequest({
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