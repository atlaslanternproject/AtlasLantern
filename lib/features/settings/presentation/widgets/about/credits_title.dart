import 'package:flutter/material.dart';
import '../../../../../core/theme/atlas_colors.dart';
class CreditsTitle extends StatelessWidget {
  const CreditsTitle({
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(
        Icons.code,
        color: AtlasColors.primary,
      ),
      title: const Text(
        'Crediti',
        style: TextStyle(
          color: Colors.white,
        ),
      ),
      subtitle: const Text(
        'AtlasLantern Team',
        style: TextStyle(
          color: Colors.white70,
        ),
      ),
    );
  }
}