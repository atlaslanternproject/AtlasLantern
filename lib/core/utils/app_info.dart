import 'package:package_info_plus/package_info_plus.dart';
class AppInfo {
  static Future<PackageInfo> get info async {
    return await PackageInfo.fromPlatform();
  }
}