/// Erreur normalisée renvoyée par la couche réseau.
class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.fieldErrors = const {},
  });

  /// Message lisible par l'utilisateur (déjà en français).
  final String message;

  /// Code HTTP, `null` lorsqu'il s'agit d'une erreur réseau.
  final int? statusCode;

  /// Erreurs par champ renvoyées par l'API, quand il y en a.
  final Map<String, String> fieldErrors;

  bool get isUnauthorized => statusCode == 401;

  bool get isNetwork => statusCode == null;

  @override
  String toString() => message;
}
