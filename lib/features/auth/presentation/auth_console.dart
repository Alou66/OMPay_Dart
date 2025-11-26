import 'dart:io';
import '../../../core/helpers/console.dart';
import '../../../core/helpers/validators.dart';
import '../data/auth_service.dart';
import '../data/models/requests/register_request.dart';
import '../data/models/requests/login_request.dart';
import '../data/models/requests/request_otp_request.dart';
import '../data/models/requests/verify_otp_request.dart';

class AuthConsole {
  final AuthService _authService;

  AuthConsole(this._authService);

  void showAuthMenu() {
    Console.menu('OMPAY Authentification', [
      'S\'inscrire',
      'Se connecter',
      'Quitter'
    ]);
  }

  void showOtpMenu() {
    Console.menu('OMPAY OTP', [
      'Demander un OTP',
      'Quitter'
    ]);
  }

  void showVerifyOtpMenu() {
    Console.menu('Vérification OTP', [
      'Vérifier l\'OTP',
      'Quitter'
    ]);
  }

  Future<void> start() async {
    while (true) {
      showAuthMenu();
      print('Choisissez une option: ');
      final choice = stdin.readLineSync()?.trim();
      switch (choice) {
        case '1':
          await register();
          break;
        case '2':
          final loggedIn = await login();
          if (loggedIn) return; // Return to main menu after successful login
          break;
        case '0':
          return;
        default:
          Console.error('Option invalide');
      }
    }
  }

  Future<void> register() async {
    final telephone = await _register();
    if (telephone != null) {
      await _handleOtpFlow();
    }
  }

  Future<bool> login() async {
    return await _login();
  }

  Future<String?> _register() async {
    // Validation du téléphone
    String telephone;
    do {
      print('Entrez votre numéro de téléphone: ');
      telephone = stdin.readLineSync()?.trim() ?? '';
      final error = Validators.validatePhone(telephone);
      if (error != null) {
        Console.error(error);
      }
    } while (Validators.validatePhone(telephone) != null);

    print('Entrez votre nom: ');
    final nom = stdin.readLineSync()?.trim() ?? '';

    print('Entrez votre prénom: ');
    final prenom = stdin.readLineSync()?.trim() ?? '';

    // Validation du mot de passe
    String password;
    do {
      print('Entrez votre mot de passe: ');
      password = stdin.readLineSync()?.trim() ?? '';
      if (password.isEmpty) {
        Console.error('Le mot de passe est requis');
      }
    } while (password.isEmpty);

    String passwordConfirmation;
    do {
      print('Confirmez votre mot de passe: ');
      passwordConfirmation = stdin.readLineSync()?.trim() ?? '';
      if (passwordConfirmation != password) {
        Console.error('Les mots de passe ne correspondent pas');
      }
    } while (passwordConfirmation != password);

    // Validation CNI
    String cni;
    do {
      print('Entrez votre CNI: ');
      cni = stdin.readLineSync()?.trim() ?? '';
      final error = Validators.validateCni(cni);
      if (error != null) {
        Console.error(error);
      }
    } while (Validators.validateCni(cni) != null);

    // Validation sexe
    String sexe;
    do {
      print('Entrez votre sexe (Homme/Femme): ');
      sexe = stdin.readLineSync()?.trim() ?? '';
      if (sexe != 'Homme' && sexe != 'Femme') {
        Console.error('Le sexe doit être "Homme" ou "Femme"');
      }
    } while (sexe != 'Homme' && sexe != 'Femme');

    print('Entrez votre date de naissance (YYYY-MM-DD): ');
    final dateNaissance = stdin.readLineSync()?.trim() ?? '';

    print('Entrez le type de compte (marchand/simple, optionnel): ');
    final typeCompte = stdin.readLineSync()?.trim();

    final request = RegisterRequest(
      telephone: telephone,
      nom: nom,
      prenom: prenom,
      password: password,
      passwordConfirmation: passwordConfirmation,
      cni: cni,
      sexe: sexe,
      dateNaissance: dateNaissance,
      typeCompte: typeCompte?.isNotEmpty == true ? typeCompte : null,
    );

    final result = await Console.withLoader('Inscription en cours...', () => _authService.register(request));
    if (result.success) {
      Console.success('Inscription réussie');
      return telephone;
    } else {
      Console.error('Erreur inscription: ${result.message}');
      return null;
    }
  }

  Future<void> _handleOtpFlow() async {
    while (true) {
      showOtpMenu();
      print('Choisissez une option: ');
      final choice = stdin.readLineSync()?.trim();
      switch (choice) {
        case '1':
          String telephone;
          do {
            print('Entrez votre numéro de téléphone: ');
            telephone = stdin.readLineSync()?.trim() ?? '';
            final error = Validators.validatePhone(telephone);
            if (error != null) {
              Console.error(error);
            }
          } while (Validators.validatePhone(telephone) != null);

          final success = await _requestOtp(telephone);
          if (success) {
            await _handleVerifyOtpFlow();
            return; // After successful verification, return to main
          }
          break;
        case '0':
          return;
        default:
          Console.error('Option invalide');
      }
    }
  }

  Future<void> _handleVerifyOtpFlow() async {
    while (true) {
      showVerifyOtpMenu();
      print('Choisissez une option: ');
      final choice = stdin.readLineSync()?.trim();
      switch (choice) {
        case '1':
          String telephone;
          do {
            print('Entrez votre numéro de téléphone: ');
            telephone = stdin.readLineSync()?.trim() ?? '';
            final error = Validators.validatePhone(telephone);
            if (error != null) {
              Console.error(error);
            }
          } while (Validators.validatePhone(telephone) != null);

          final success = await _verifyOtp(telephone);
          if (success) {
            return; // User is now logged in, return to main
          }
          break;
        case '0':
          return;
        default:
          Console.error('Option invalide');
      }
    }
  }

  Future<bool> _login() async {
    // Validation du téléphone
    String telephone;
    do {
      print('Entrez votre numéro de téléphone: ');
      telephone = stdin.readLineSync()?.trim() ?? '';
      final error = Validators.validatePhone(telephone);
      if (error != null) {
        Console.error(error);
      }
    } while (Validators.validatePhone(telephone) != null);

    print('Entrez votre mot de passe: ');
    final password = stdin.readLineSync()?.trim() ?? '';

    final request = LoginRequest(
      telephone: telephone,
      password: password,
    );

    final result = await Console.withLoader('Connexion en cours...', () => _authService.login(request));
    if (result.success) {
      Console.success('Connexion réussie');
      return true;
    } else {
      Console.error('Erreur connexion: ${result.message}');
      return false;
    }
  }

  Future<bool> _requestOtp(String telephone) async {
    final request = RequestOtpRequest(telephone: telephone);

    final result = await Console.withLoader('Envoi de l\'OTP...', () => _authService.requestOtp(request));
    if (result.success) {
      Console.success('OTP envoyé avec succès');
      return true;
    } else {
      Console.error('Erreur envoi OTP: ${result.message}');
      return false;
    }
  }

  Future<bool> _verifyOtp(String telephone) async {
    // Validation OTP
    String otpCode;
    do {
      print('Entrez le code OTP: ');
      otpCode = stdin.readLineSync()?.trim() ?? '';
      final error = Validators.validateOtp(otpCode);
      if (error != null) {
        Console.error(error);
      }
    } while (Validators.validateOtp(otpCode) != null);

    final request = VerifyOtpRequest(
      telephone: telephone,
      otpCode: otpCode,
    );

    final result = await Console.withLoader('Vérification de l\'OTP...', () => _authService.verifyOtp(request));
    if (result.success) {
      Console.success('OTP vérifié avec succès');
      return true;
    } else {
      Console.error('Erreur vérification OTP: ${result.message}');
      return false;
    }
  }

}