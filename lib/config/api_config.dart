/// Configuration de l'accès à l'API ESSIVIVI.
///
/// L'URL peut être surchargée au lancement, sans modifier le code :
///
/// ```sh
/// flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000/api/v1
/// ```
///
/// Valeurs usuelles :
/// - Émulateur Android : `http://10.0.2.2:8000/api/v1`
/// - Simulateur iOS / desktop : `http://127.0.0.1:8000/api/v1`
/// - Téléphone physique : `http://<IP-LAN-du-PC>:8000/api/v1`
class ApiConfig {
  const ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );

  static const Duration timeout = Duration(seconds: 15);
}
