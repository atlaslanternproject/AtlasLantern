// Card delle impostazioni (idea di AmaterasuSettingsCard): icona, titolo,
// sottotitolo e freccia. Tre usi:
// - onTap → apre una sottopagina;
// - comingSoon → voce visibile ma non pronta: al tocco "Funzionalità in arrivo";
// - children + expanded → si apre sul posto (es. cambio password).
// Solo token del tema. Se cambia l'aspetto delle card: cambiarlo qui.
import 'package:flutter/material.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
import '../../theme/atlas_spacing.dart';
import '../feedback/coming_soon.dart';

class AtlasSettingsCard extends StatelessWidget {
  const AtlasSettingsCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.comingSoon = false,
    this.comingSoonMessage,
    this.expanded = false,
    this.children = const [],
    this.trailing,
  });

  /// Al posto della freccia (es. un interruttore). Ignorato per le voci in arrivo.
  final Widget? trailing;

  final IconData icon;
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AtlasRadius.md),
        onTap: comingSoon
            ? () => showComingSoon(context, message: comingSoonMessage)
            : onTap,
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
                      Icon(icon, color: context.atlas.primary),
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
                            Text(
                              subtitle,
                              style: text.bodySmall
                                  ?.copyWith(color: context.atlas.textMuted),
                            ),
                          ],
                        ),
                      ),
                      if (trailing != null && !comingSoon)
                        trailing!
                      else
                      Icon(
                        // Clessidra = in arrivo; freccia = apre/espande.
                        comingSoon
                            ? Icons.hourglass_empty
                            : (children.isNotEmpty
                                ? (expanded
                                    ? Icons.expand_less
                                    : Icons.expand_more)
                                : Icons.chevron_right),
                        color: context.atlas.textMuted,
                      ),
                    ],
                  ),
                ),
                if (showChildren)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AtlasSpacing.md,
                      0,
                      AtlasSpacing.md,
                      AtlasSpacing.md,
                    ),
                    // Tutta la larghezza della card, allineato a sinistra
                    // (prima il testo era centrato e stretto su computer).
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
