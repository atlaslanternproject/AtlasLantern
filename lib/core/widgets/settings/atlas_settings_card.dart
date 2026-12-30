// Card delle impostazioni (idea di AmaterasuSettingsCard): icona, titolo,
// sottotitolo e freccia. Tre usi:
// - onTap → apre una sottopagina;
// - comingSoon → voce visibile ma non pronta: al tocco "Funzionalità in arrivo";
// - children + expanded → si apre sul posto (es. cambio password).
// Icona: [iconAsset] (icone del proprietario, AtlasIcon) oppure [icon] (Flutter).
// Solo token del tema. Se cambia l'aspetto delle card: cambiarlo qui.
import 'package:flutter/material.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
import '../../theme/atlas_spacing.dart';
import '../feedback/coming_soon.dart';
import '../icons/atlas_icon.dart';
import '../common/atlas_hover.dart';

class AtlasSettingsCard extends StatelessWidget {
  const AtlasSettingsCard({
    super.key,
    this.icon,
    this.iconAsset,
    this.leading,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.comingSoon = false,
    this.comingSoonMessage,
    this.expanded = false,
    this.children = const [],
    this.trailing,
  }) : assert(icon != null || iconAsset != null, 'serve icon o iconAsset');

  /// Al posto della freccia (es. un interruttore). Ignorato per le voci in arrivo.
  final Widget? trailing;

  /// Al posto dell'icona (es. il ritratto di un personaggio); null = l'icona.
  final Widget? leading;

  final IconData? icon;

  /// Icona del proprietario (costante di AtlasIcons): ha la precedenza su [icon].
  final String? iconAsset;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool comingSoon;

  /// Testo specifico per le voci in arrivo (se manca, quello generico).
  final String? comingSoonMessage;
  final bool expanded;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final showChildren = expanded && children.isNotEmpty;
    return AtlasHover(
      radius: AtlasRadius.md,
      scale: 1.01,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AtlasRadius.md),
          onTap: comingSoon ? () => showComingSoon(context, message: comingSoonMessage) : onTap,
          child: Ink(
            decoration: BoxDecoration(
              color: context.atlas.surface,
              borderRadius: BorderRadius.circular(AtlasRadius.md),
              border: Border.all(color: context.atlas.border),
            ),
            child: AnimatedSize(
              duration: const Duration(milliseconds: 220),
              alignment: Alignment.topCenter,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AtlasSpacing.md),
                    child: Row(
                      children: [
                        leading ??
                            (iconAsset != null
                                ? AtlasIcon(iconAsset!, color: context.atlas.primary)
                                : Icon(icon, color: context.atlas.primary)),
                        const SizedBox(width: AtlasSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: text.titleMedium?.copyWith(
                                  color: context.atlas.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: AtlasSpacing.xs),
                              Text(subtitle, style: text.bodySmall?.copyWith(color: context.atlas.textMuted)),
                            ],
                          ),
                        ),
                        if (trailing != null && !comingSoon)
                          trailing!
                        else if (comingSoon)
                          // Segno "in arrivo" (icona del proprietario).
                          AtlasIcon(AtlasIcons.comingSoon, color: context.atlas.textMuted)
                        // Freccia solo se il tocco fa qualcosa (04/12/2026): le card solo
                        // informative e quelle sempre aperte (es. Ritratto) non la mostrano.
                        // Regola unica: giù = si espande sul posto, destra = apre una sottopagina.
                        else if (onTap != null)
                          Icon(
                            // Freccia = apre la sottopagina o si espande sul posto.
                            children.isNotEmpty
                                ? (expanded ? Icons.expand_less : Icons.expand_more)
                                : Icons.chevron_right,
                            color: context.atlas.textMuted,
                          ),
                      ],
                    ),
                  ),
                  if (showChildren)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AtlasSpacing.md, 0, AtlasSpacing.md, AtlasSpacing.md),
                      // Tutta la larghezza della card, allineato a sinistra
                      // (prima il testo era centrato e stretto su computer).
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
