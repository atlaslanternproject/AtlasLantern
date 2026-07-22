import 'package:flutter/material.dart';
import '../settings_section.dart';
import 'version_title.dart';
import 'credits_title.dart';
import 'licenses_title.dart';
class AboutModule extends StatelessWidget {
  const AboutModule({
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: 'Informazioni',
      icon: Icons.info_outline,
      child: Column(
        children: [
          const VersionTitle(),
          const CreditsTitle(),
          const LicensesTitle(),
        ],
      ),
    );
  }
}