/// Configuration applicative TchadElan optimisée pour le terrain tchadien.
class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    this.connectTimeout = const Duration(seconds: 60),
    this.receiveTimeout = const Duration(seconds: 65),
  });

  factory AppConfig.fromEnvironment() {
    const baseUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://127.0.0.1:8000',
    );
    return const AppConfig(apiBaseUrl: baseUrl);
  }

  final String apiBaseUrl;
  final Duration connectTimeout;
  final Duration receiveTimeout;
}
