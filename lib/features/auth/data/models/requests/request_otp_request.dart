class RequestOtpRequest {
  final String telephone;

  RequestOtpRequest({
    required this.telephone,
  });

  Map<String, dynamic> toJson() {
    return {
      'telephone': telephone,
    };
  }
}