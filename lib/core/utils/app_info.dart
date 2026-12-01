// Nome, versione e build dell'app (letti da pubspec.yaml tramite package_info_plus).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppInfo {
  static Future<PackageInfo> get info async {
    return await PackageInfo.fromPlatform();
  }
}

/// Versione e build per le pagine (es. Impostazioni > Informazioni).
final packageInfoProvider = FutureProvider<PackageInfo>((ref) => AppInfo.info);
