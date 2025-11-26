class LoginRequest {
  final String telephone;
  final String password;

  LoginRequest({
    required this.telephone,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'telephone': telephone,
      'password': password,
    };
  }
}