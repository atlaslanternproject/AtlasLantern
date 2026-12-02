// Intestazione delle pagine (freccia indietro facoltativa, titolo, sottotitolo).
// Resta fissa in alto perché la usa AtlasFixedHeaderPage (layout/atlas_fixed_header_page.dart).
import 'package:flutter/material.dart';
import '../../theme/atlas_palette.dart';
import '../../l10n/l10n_extension.dart';
import '../../theme/atlas_spacing.dart';
class AtlasSettingsHeader extends StatelessWidget {
  final String title;
  /// null = niente freccia indietro (pagine principali, es. Impostazioni).
  final VoidCallback? onBack;
  final String? subtitle;
  const AtlasSettingsHeader({
    super.key,
    required this.title,
    this.onBack,
    this.subtitle,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AtlasSpacing.md,
        vertical: AtlasSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (onBack != null) ...[
            IconButton(
              onPressed: onBack,
              icon: const Icon(
                Icons.arrow_back_ios_new,
              ),
              color: context.atlas.textPrimary,
              tooltip: context.l10n.commonBack,
            ),
            const SizedBox(
              width: 8,
            ),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: context.atlas.textPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(
                    height: 4,
                  ),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      color: context.atlas.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}