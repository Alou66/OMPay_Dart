class BalanceResponse {
  final String? compteId;
  final String? numeroCompte;
  final double solde;
  final String devise;

  BalanceResponse({
    this.compteId,
    this.numeroCompte,
    required this.solde,
    required this.devise,
  });

  factory BalanceResponse.fromJson(dynamic json) {
    if (json == null || json is! Map<String, dynamic>) {
      throw Exception('Invalid balance data');
    }
    return BalanceResponse(
      compteId: json['compte_id'],
      numeroCompte: json['numero_compte'],
      solde: json['solde'] is num ? (json['solde'] as num).toDouble() : double.parse(json['solde'].toString()),
      devise: json['devise'] ?? 'FCFA',
    );
  }
}