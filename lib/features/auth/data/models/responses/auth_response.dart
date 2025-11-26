class User {
  final String nom;
  final String prenom;
  final String telephone;
  final String? email;

  User({
    required this.nom,
    required this.prenom,
    required this.telephone,
    this.email,
  });

  factory User.fromJson(dynamic json) {
    if (json == null || json is! Map<String, dynamic>) {
      throw Exception('Invalid user data');
    }
    return User(
      nom: json['nom'],
      prenom: json['prenom'],
      telephone: json['telephone'],
      email: json['email'],
    );
  }
}

class Compte {
  final String numeroCompte;
  final String type;
  final String statut;
  final double solde;
  final String devise;
  final String? codeMarchand;

  Compte({
    required this.numeroCompte,
    required this.type,
    required this.statut,
    required this.solde,
    required this.devise,
    this.codeMarchand,
  });

  factory Compte.fromJson(dynamic json) {
    if (json == null || json is! Map<String, dynamic>) {
      throw Exception('Invalid compte data');
    }
    return Compte(
      numeroCompte: json['numero_compte'],
      type: json['type'],
      statut: json['statut'],
      solde: json['solde'] is num ? (json['solde'] as num).toDouble() : double.parse(json['solde'].toString()),
      devise: json['devise'],
      codeMarchand: json['code_marchand'],
    );
  }
}

class AuthResponse {
  final String token;
  final String tokenType;

  AuthResponse({
    required this.token,
    required this.tokenType,
  });

  factory AuthResponse.fromJson(dynamic json) {
    if (json == null || json is! Map<String, dynamic>) {
      throw Exception('Invalid auth response format');
    }
    return AuthResponse(
      token: json['token'],
      tokenType: json['token_type'],
    );
  }
}