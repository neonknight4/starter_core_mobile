class Config {
  static const baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:8081/api', // Android emulator → localhost
    // iOS simulator: use 'http://localhost:8081/api'
    // Override: flutter run --dart-define=API_URL=http://192.168.1.x:8081/api
  );
}
