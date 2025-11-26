class TransferRequest {
  final String recipientTelephone;
  final double amount;
  final String? description;

  TransferRequest({
    required this.recipientTelephone,
    required this.amount,
    this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'recipient_telephone': recipientTelephone,
      'amount': amount,
      'description': description,
    };
  }
}