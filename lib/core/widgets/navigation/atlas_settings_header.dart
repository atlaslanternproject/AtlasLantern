// Intestazione delle pagine (freccia indietro facoltativa, titolo, sottotitolo).
// Pagine principali (senza freccia): a destra il simbolo della classe (Q11-5).
// Resta fissa in alto perché la usa AtlasFixedHeaderPage (layout/atlas_fixed_header_page.dart).
import 'package:flutter/material.dart';
import '../../theme/atlas_typography.dart';
import '../../theme/atlas_palette.dart';
import '../../l10n/l10n_extension.dart';
import '../../theme/atlas_spacing.dart';
import '../layout/atlas_page_inset.dart';
import '../class_symbols/class_symbol_badge.dart';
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
    // Margini laterali uguali a quelli dell'elenco sotto (atlas_layout.dart).
    final inset = AtlasPageInset.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        inset,
        AtlasSpacing.md,
        inset,
        AtlasSpacing.md,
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
              width: AtlasSpacing.sm,
            ),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AtlasText.pageTitle.withTitleFont(context).copyWith(
                    color: context.atlas.textPrimary,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(
                    height: AtlasSpacing.xs,
                  ),
                  Text(
                    subtitle!,
                    style: AtlasText.subtitle.copyWith(
                      color: context.atlas.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Q11-5: simbolo grande della classe, solo nelle pagine principali.
          if (onBack == null) const ClassSymbolBadge(),
        ],
      ),
    );
  }
}
