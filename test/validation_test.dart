import 'package:test/test.dart';
import 'package:ompay_client/features/auth/data/models/requests/register_request.dart';

void main() {
  group('Validation', () {
    test('RegisterRequest toJson includes all fields', () {
      final request = RegisterRequest(
        telephone: '771234567',
        nom: 'Doe',
        prenom: 'John',
        password: 'password123',
        passwordConfirmation: 'password123',
        cni: '123456789',
        sexe: 'Homme',
        dateNaissance: '1990-01-01',
        typeCompte: 'simple',
      );
      final json = request.toJson();
      expect(json.length, 9);
      expect(json['type_compte'], 'simple');
    });
  });
}