class VerifyOtpRequest {
  final String telephone;
  final String otpCode;

  VerifyOtpRequest({
    required this.telephone,
    required this.otpCode,
  });

  Map<String, dynamic> toJson() {
    return {
      'telephone': telephone,
      'otp': otpCode,
    };
  }
}