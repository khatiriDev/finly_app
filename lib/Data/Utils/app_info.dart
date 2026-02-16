import 'package:package_info_plus/package_info_plus.dart';

class AppInfo {
  /// Returns the app version in the form '1.0.0+1'
  static Future<String> getVersion() async {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  }
}
