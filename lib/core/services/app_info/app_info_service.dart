import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Service exposing platform-specific package details (app name, version, build version)
/// without hardcoding values inside screen widgets.
class AppInfoService {
  final PackageInfo _packageInfo;

  AppInfoService(this._packageInfo);

  /// The application name (e.g., 'StaySathi').
  String get appName => _packageInfo.appName.isNotEmpty ? _packageInfo.appName : 'StaySathi';

  /// The package version string (e.g., '1.0.0').
  String get version => _packageInfo.version.isNotEmpty ? _packageInfo.version : '1.0.0';

  /// The package build number (e.g., '1').
  String get buildNumber => _packageInfo.buildNumber.isNotEmpty ? _packageInfo.buildNumber : '1';
}

/// Provider to initialize and fetch the [AppInfoService].
final appInfoServiceProvider = FutureProvider<AppInfoService>((ref) async {
  final packageInfo = await PackageInfo.fromPlatform();
  return AppInfoService(packageInfo);
});
