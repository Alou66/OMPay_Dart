import 'dart:convert';
import 'dart:io';

void main() async {
  print('🔐 Test OTP avec API Laravel');
  print('==============================');

  // Test 1: Demander un OTP
  print('\n1. Demande d\'OTP...');
  
  final request = await HttpClient().postUrl(
    Uri.parse('http://localhost:8000/api/v1/auth/request-otp')
  );
  
  request.headers.set('Content-Type', 'application/json');
  
  final requestBody = jsonEncode({
    'telephone': '771234567'  // Numéro de test
  });
  
  request.write(requestBody);
  
  final response = await request.close();
  final responseBody = await response.transform(utf8.decoder).join();
  
  print('Status: ${response.statusCode}');
  
  if (response.statusCode == 200) {
    final data = jsonDecode(responseBody);
    print('✅ Réponse: ${data['message']}');
    
    // En mode debug, récupérer l'OTP
    if (data['data'] != null && data['data']['debug_otp'] != null) {
      final otp = data['data']['debug_otp'];
      print('🔍 OTP DEBUG: $otp');
      
      // Test 2: Vérifier l'OTP
      print('\n2. Vérification de l\'OTP...');
      await verifyOTP('771234567', otp);
    } else {
      print('❌ Pas d\'OTP debug dans la réponse');
    }
  } else {
    print('❌ Erreur: $responseBody');
  }
}

Future<void> verifyOTP(String telephone, String otp) async {
  final request = await HttpClient().postUrl(
    Uri.parse('http://localhost:8000/api/v1/auth/verify-otp')
  );
  
  request.headers.set('Content-Type', 'application/json');
  
  final requestBody = jsonEncode({
    'telephone': telephone,
    'otp': otp
  });
  
  request.write(requestBody);
  
  final response = await request.close();
  final responseBody = await response.transform(utf8.decoder).join();
  
  print('Status vérification: ${response.statusCode}');
  
  if (response.statusCode == 200) {
    final data = jsonDecode(responseBody);
    print('✅ Vérification réussie: ${data['message']}');
    
    if (data['token'] != null) {
      print('🔑 Token reçu: ${data['token'].substring(0, 20)}...');
    }
  } else {
    print('❌ Échec vérification: $responseBody');
  }
}
