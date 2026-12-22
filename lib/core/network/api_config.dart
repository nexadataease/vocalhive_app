/// Backend settings.
///
/// Pass the base URL at build time:
/// `flutter run --dart-define=API_BASE_URL=https://api.example.com/api/v1`
///
/// Android emulator: use `http://10.0.2.2:8000/api/v1`.
/// iOS simulator / desktop / web: `http://127.0.0.1:8000/api/v1`.
abstract final class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000/api/v1',
  );

  static const Duration timeout = Duration(seconds: 20);
}
