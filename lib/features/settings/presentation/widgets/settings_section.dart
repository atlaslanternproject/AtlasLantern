import 'package:flutter/material.dart';
import '../../../../core/widgets/cards/atlas_card.dart';
import '../../../../core/theme/atlas_colors.dart';
import '../../../../core/theme/atlas_spacing.dart';
class SettingsSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  const SettingsSection({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
  });
  @override
  Widget build(BuildContext context) {
    return AtlasCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: AtlasColors.primary,
                size: 26,
              ),
              const SizedBox(
                width: AtlasSpacing.sm,
              ),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(
            height: AtlasSpacing.sm,
          ),
          child,
        ],
      ),
    );
  }
}