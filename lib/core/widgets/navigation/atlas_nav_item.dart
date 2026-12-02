import 'package:flutter/material.dart';
import '../../theme/atlas_typography.dart';
import '../../theme/atlas_palette.dart';
class AtlasNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const AtlasNavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: selected
                    ? context.atlas.navActive
                    : context.atlas.textMuted,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: AtlasText.caption.copyWith(
                  color: selected
                      ? context.atlas.navActive
                      : context.atlas.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}