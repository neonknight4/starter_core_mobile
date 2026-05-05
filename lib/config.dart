class Config {
  static const baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:8081/api', // web/desktop dev default
    // Android emulator: flutter run --dart-define=API_URL=http://10.0.2.2:8081/api
    // Production: flutter run --dart-define=API_URL=https://yourserver.com/api
  );
}
