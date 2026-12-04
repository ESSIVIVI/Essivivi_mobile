import 'dart:convert';

import 'package:essivivi/data/api_client.dart';
import 'package:essivivi/data/api_exception.dart';
import 'package:essivivi/data/auth_api.dart';
import 'package:essivivi/data/auth_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const String _baseUrl = 'http://localhost:8000/api/v1';

AuthApi _apiWith(MockClient client) {
  return AuthApi(client: ApiClient(client: client, baseUrl: _baseUrl));
}

http.Response _json(Object body, int statusCode) {
  return http.Response(
    jsonEncode(body),
    statusCode,
    headers: {'content-type': 'application/json'},
  );
}

void main() {
  test('login renvoie la session et l\'utilisateur', () async {
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/api/v1/auth/login');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['email'], 'client@essivivi.test');
      expect(body['password'], 'motdepasse');
      return _json({
        'access': 'access-token',
        'refresh': 'refresh-token',
        'user': {
          'id': 7,
          'email': 'client@essivivi.test',
          'first_name': 'Awa',
          'last_name': 'Diallo',
          'role': 'client',
          'two_factor_enabled': false,
        },
      }, 200);
    });

    final outcome = await _apiWith(
      client,
    ).login(email: 'client@essivivi.test', password: 'motdepasse');

    expect(outcome, isA<LoginSucceeded>());
    final session = (outcome as LoginSucceeded).session;
    expect(session.accessToken, 'access-token');
    expect(session.refreshToken, 'refresh-token');
    expect(session.user.fullName, 'Awa Diallo');
    expect(session.user.isClient, isTrue);
  });

  test('login signale la double authentification requise', () async {
    final client = MockClient((request) async {
      return _json({
        'two_factor_required': true,
        'email': 'agent@essivivi.test',
      }, 200);
    });

    final outcome = await _apiWith(
      client,
    ).login(email: 'agent@essivivi.test', password: 'motdepasse');

    expect(outcome, isA<LoginNeedsTwoFactor>());
    expect((outcome as LoginNeedsTwoFactor).email, 'agent@essivivi.test');
  });

  test('login traduit une erreur non_field_errors', () async {
    final client = MockClient((request) async {
      return _json({
        'non_field_errors': ['Identifiants invalides.'],
      }, 400);
    });

    expect(
      () => _apiWith(
        client,
      ).login(email: 'inconnu@essivivi.test', password: 'faux'),
      throwsA(
        isA<ApiException>()
            .having((error) => error.message, 'message', 'Identifiants invalides.')
            .having((error) => error.statusCode, 'statusCode', 400),
      ),
    );
  });

  test('register transmet tous les champs attendus par l\'API', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/v1/auth/register');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['email'], 'pro@essivivi.test');
      expect(body['phone'], '+2250102030405');
      expect(body['first_name'], 'Awa');
      expect(body['last_name'], 'Diallo');
      expect(body['business_name'], 'Chez Awa');
      expect(body['establishment_type'], 'bar');
      expect(body['password'], 'motdepasse');
      expect(body['confirm_password'], 'motdepasse');
      return _json({'detail': 'Compte créé.'}, 201);
    });

    await _apiWith(client).register(
      email: 'pro@essivivi.test',
      phone: '+2250102030405',
      password: 'motdepasse',
      confirmPassword: 'motdepasse',
      firstName: 'Awa',
      lastName: 'Diallo',
      businessName: 'Chez Awa',
      establishmentType: 'bar',
    );
  });
}
