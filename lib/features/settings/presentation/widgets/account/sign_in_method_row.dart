// Una riga di "Metodi di accesso": icona, nome, stato e un pulsante
// (Aggiungi / Rimuovi; "in arrivo" per i metodi non ancora pronti).
// Rimuovi è spento se è l'ultimo metodo. Pulsanti alti almeno 48 px.
// [logoAsset]: logo ufficiale del servizio (Google, Discord: atlas_brand_logos.dart),
// mai ricolorato (regole dei loro kit del marchio); se non collegato è attenuato.
// [iconAsset] (22/12/2026): icona del proprietario (AtlasIcons), colorata come [icon].
import 'package:flutter/material.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/widgets/feedback/coming_soon.dart';
import '../../../../../core/widgets/icons/atlas_brand_logos.dart';
import '../../../../../core/widgets/icons/atlas_icon.dart';

class SignInMethodRow extends StatelessWidget {
  const SignInMethodRow({
    super.key,
    this.icon,
    this.iconAsset,
    this.logoAsset,
    required this.name,
    required this.linked,
    required this.canRemove,
    this.onAdd,
    this.onRemove,
    this.comingSoon = false,
  });

  final IconData? icon;
  final String? iconAsset;
  final String? logoAsset;
  final String name;
  final bool linked;
  final bool canRemove;
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;
  final bool comingSoon;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final VoidCallback? action = comingSoon
        ? () => showComingSoon(context, message: l10n.accountDiscordComingSoon)
        : linked
            ? (canRemove ? onRemove : null)
            : onAdd;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
      child: Row(
        children: [
          if (logoAsset case final logo?)
            AtlasBrandLogo(logo, dimmed: !linked)
          else if (iconAsset case final asset?)
            AtlasIcon(asset, size: 24, color: linked ? context.atlas.primary : context.atlas.textMuted)
          else
            Icon(icon, color: linked ? context.atlas.primary : context.atlas.textMuted),
          const SizedBox(width: AtlasSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: text.bodyMedium?.copyWith(color: context.atlas.textPrimary)),
                Text(
                  linked ? l10n.accountLinkedActive : l10n.accountLinkedNotActive,
                  style: text.bodySmall?.copyWith(color: context.atlas.textMuted),
                ),
              ],
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(AtlasLayout.minTouchTarget, AtlasLayout.minTouchTarget),
            ),
            onPressed: action,
            child: Text(comingSoon
                ? l10n.commonComingSoonShort
                : linked
                    ? l10n.accountMethodRemove
                    : l10n.accountMethodAdd),
          ),
        ],
      ),
    );
  }
}
