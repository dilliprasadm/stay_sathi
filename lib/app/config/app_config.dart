import 'environment.dart';

class AppConfig {
  AppConfig._();

  static late Environment _environment;

  static void initialize(Environment env) {
    _environment = env;
  }

  static Environment get environment => _environment;

  static bool get isDev => _environment.type == EnvType.development;
  static bool get isStaging => _environment.type == EnvType.staging;
  static bool get isProd => _environment.type == EnvType.production;
}
