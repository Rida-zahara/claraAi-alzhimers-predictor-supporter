class ApiConstants {
  /// Change this to your backend IP/domain in production.
  /// For Android emulator use 10.0.2.2, for iOS simulator use localhost.
  static const String baseUrl = 'http://127.0.0.1:8000/api/v1';

  static const String predict = '$baseUrl/predict/';
  static const String health = '$baseUrl/health/';
  static const String explainSamples = '$baseUrl/explain/samples';
  static const String login = '$baseUrl/auth/login';
  static const String register = '$baseUrl/auth/register';

  static const Duration timeout = Duration(seconds: 60);
}
