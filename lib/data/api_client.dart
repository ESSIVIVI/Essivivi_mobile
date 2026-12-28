import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'api_exception.dart';

/// Client HTTP minimaliste : JSON, jeton Bearer et erreurs traduites.
class ApiClient {
  ApiClient({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  String get baseUrl => _baseUrl;

  Future<Map<String, dynamic>> get(String path, {String? token}) {
    return _send('GET', path, token: token);
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Object? body,
    String? token,
  }) {
    return _send('POST', path, body: body, token: token);
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Object? body,
    String? token,
  }) {
    return _send('PATCH', path, body: body, token: token);
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Object? body,
    String? token,
  }) {
    return _send('PUT', path, body: body, token: token);
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Object? body,
    String? token,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    http.Response response;
    try {
      final request = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) {
        request.body = jsonEncode(body);
      }
      final streamed = await _client.send(request).timeout(ApiConfig.timeout);
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw const ApiException(
        'Le serveur met trop de temps à répondre. Réessayez.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Impossible de joindre le serveur. Vérifiez votre connexion.',
      );
    } on Exception {
      throw const ApiException(
        'Une erreur réseau est survenue. Réessayez.',
      );
    }

    final decoded = _decode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded == null) {
        return const {};
      }
      return {'data': decoded};
    }

    throw _errorFrom(response.statusCode, decoded);
  }

  dynamic _decode(String body) {
    if (body.isEmpty) {
      return null;
    }
    try {
      return jsonDecode(body);
    } catch (_) {
      return null;
    }
  }

  ApiException _errorFrom(int statusCode, dynamic decoded) {
    String? message;
    final fieldErrors = <String, String>{};

    if (decoded is Map<String, dynamic>) {
      final detail = decoded['detail'];
      if (detail is String && detail.isNotEmpty) {
        message = detail;
      }

      final nonField = decoded['non_field_errors'];
      if (nonField is List && nonField.isNotEmpty) {
        message ??= nonField.first.toString();
      }

      for (final entry in decoded.entries) {
        if (entry.key == 'detail' || entry.key == 'non_field_errors') {
          continue;
        }
        final value = entry.value;
        if (value is List && value.isNotEmpty) {
          fieldErrors[entry.key] = value.first.toString();
          message ??= value.first.toString();
        } else if (value is String && value.isNotEmpty) {
          fieldErrors[entry.key] = value;
          message ??= value;
        }
      }
    } else if (decoded is List && decoded.isNotEmpty) {
      message = decoded.first.toString();
    }

    message ??= switch (statusCode) {
      400 => 'La demande est invalide.',
      401 => 'Identifiants invalides.',
      403 => 'Accès refusé.',
      404 => 'Ressource introuvable.',
      429 => 'Trop de tentatives. Patientez un instant.',
      >= 500 => 'Erreur serveur. Réessayez plus tard.',
      _ => 'Une erreur est survenue.',
    };

    return ApiException(
      message,
      statusCode: statusCode,
      fieldErrors: fieldErrors,
    );
  }

  void close() => _client.close();
}
