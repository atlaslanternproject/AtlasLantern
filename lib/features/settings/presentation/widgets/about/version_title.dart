import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../../../core/utils/app_info.dart';
import '../../../../../core/theme/atlas_colors.dart';
class VersionTitle extends StatelessWidget {
  const VersionTitle({
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: AppInfo.info,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const ListTile(
            title: Text(
              'Versione',
              style: TextStyle(
                color: Colors.white,
              ),
            ),
            subtitle: Text(
              'Caricamento...',
            ),
          );
        }
        final info = snapshot.data!;
        return ListTile(
          leading: const Icon(
            Icons.new_releases_outlined,
            color: AtlasColors.primary,
          ),
          title: const Text(
            'Versione',
            style: TextStyle(
              color: Colors.white,
            ),
          ),
          subtitle: Text(
            '${info.version} (${info.buildNumber})',
            style: const TextStyle(
              color: Colors.white70,
            ),
          ),
        );
      },
    );
  }
}