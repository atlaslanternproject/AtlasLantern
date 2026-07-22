import 'package:flutter/material.dart';
import '../../../../../core/theme/atlas_colors.dart';
class LicensesTitle extends StatelessWidget {
  const LicensesTitle({
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(
        Icons.description_outlined,
        color: AtlasColors.primary,
      ),
      title: const Text(
        'Licenze',
        style: TextStyle(
          color: Colors.white,
        ),
      ),
      subtitle: const Text(
        'Informazioni software',
        style: TextStyle(
          color: Colors.white70,
        ),
      ),
    );
  }
}