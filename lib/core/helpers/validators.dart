/// Utilitaires de validation pour les inputs utilisateur
class Validators {
  /// Valide un numéro de téléphone sénégalais
  /// Format: 77/78/76/70 suivi de 7 chiffres
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le numéro de téléphone est requis';
    }

    final phoneRegex = RegExp(r'^7[04768]\d{7}$');
    if (!phoneRegex.hasMatch(value)) {
      return 'Numéro de téléphone invalide (format: 77XXXXXXX, 78XXXXXXX, 76XXXXXXX ou 70XXXXXXX)';
    }

    return null; // Valide
  }

  /// Valide un montant en FCFA
  /// Entre 100 et 1 000 000 FCFA
  static String? validateAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le montant est requis';
    }

    final amount = int.tryParse(value);
    if (amount == null) {
      return 'Le montant doit être un nombre entier';
    }

    if (amount < 100) {
      return 'Le montant minimum est de 100 FCFA';
    }

    if (amount > 1000000) {
      return 'Le montant maximum est de 1 000 000 FCFA';
    }

    return null; // Valide
  }

  /// Valide un code OTP
  /// 6 chiffres exactement
  static String? validateOtp(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le code OTP est requis';
    }

    final otpRegex = RegExp(r'^\d{6}$');
    if (!otpRegex.hasMatch(value)) {
      return 'Le code OTP doit contenir exactement 6 chiffres';
    }

    return null; // Valide
  }

  /// Valide une CNI
  /// Format: 2 lettres suivies de 9 chiffres
  static String? validateCni(String? value) {
    if (value == null || value.isEmpty) {
      return 'La CNI est requise';
    }

    final cniRegex = RegExp(r'^[A-Z]{2}\d{9}$');
    if (!cniRegex.hasMatch(value)) {
      return 'CNI invalide (format: AB123456789)';
    }

    return null; // Valide
  }

  /// Valide un numéro de compte
  /// Format à définir selon l'API (pour l'instant, non vide)
  static String? validateAccountNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le numéro de compte est requis';
    }

    // TODO: Ajouter validation spécifique si définie dans l'API
    return null;
  }
}