class RegisterRequest {
  final String telephone;
  final String nom;
  final String prenom;
  final String password;
  final String passwordConfirmation;
  final String cni;
  final String sexe;
  final String dateNaissance;
  final String? typeCompte;

  RegisterRequest({
    required this.telephone,
    required this.nom,
    required this.prenom,
    required this.password,
    required this.passwordConfirmation,
    required this.cni,
    required this.sexe,
    required this.dateNaissance,
    this.typeCompte,
  });

  Map<String, dynamic> toJson() {
    return {
      'telephone': telephone,
      'nom': nom,
      'prenom': prenom,
      'password': password,
      'password_confirmation': passwordConfirmation,
      'cni': cni,
      'sexe': sexe,
      'date_naissance': dateNaissance,
      'type_compte': typeCompte,
    };
  }
}