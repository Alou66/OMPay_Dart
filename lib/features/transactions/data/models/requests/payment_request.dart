class PaymentRequest {
  final String numeroOuCode;
  final double amount;

  PaymentRequest({
    required this.numeroOuCode,
    required this.amount,
  });

  Map<String, dynamic> toJson() {
    return {
      'numero_ou_code': numeroOuCode,
      'montant': amount,
    };
  }
}