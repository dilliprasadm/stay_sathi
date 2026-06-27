enum EnvType {
  development,
  staging,
  production,
}

class Environment {
  final EnvType type;
  final String apiBaseUrl;
  final bool enableLogging;
  final Duration connectTimeout;

  const Environment({
    required this.type,
    required this.apiBaseUrl,
    required this.enableLogging,
    this.connectTimeout = const Duration(seconds: 15),
  });

  static const Environment dev = Environment(
    type: EnvType.development,
    apiBaseUrl: 'https://dev-api.staysathi.in/v1',
    enableLogging: true,
  );

  static const Environment staging = Environment(
    type: EnvType.staging,
    apiBaseUrl: 'https://staging-api.staysathi.in/v1',
    enableLogging: true,
  );

  static const Environment prod = Environment(
    type: EnvType.production,
    apiBaseUrl: 'https://api.staysathi.in/v1',
    enableLogging: false,
  );
}
