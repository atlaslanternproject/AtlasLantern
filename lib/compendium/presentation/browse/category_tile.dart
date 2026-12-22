// COMPENDIO — riquadro di una categoria all'ingresso (Q11-3; aspetto del mockup
// Compendio dalle correzioni del 09/12/2026, punto 5): icona grande al centro con
// l'alone del colore della categoria (atlas_category_colors.dart), sotto nome e numero
// di voci ("in arrivo" se non ci sono ancora dati) e NEW se dentro c'è qualcosa di
// nuovo. Le categorie in arrivo avvisano al tocco come le altre voci non pronte.
// Sul computer: mano, alone e leggero ingrandimento al passaggio (AtlasHover).
// Area da toccare grande quanto il riquadro. Se l'icona è troppo grande: _iconBig.
import 'package:flutter/material.dart';
import '../../../core/widgets/feedback/atlas_new_badge.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_category_colors.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/common/atlas_hover.dart';
import '../../../core/widgets/feedback/coming_soon.dart';
import '../../../core/widgets/icons/item_icon.dart';
import '../../../core/widgets/icons/spell_icon.dart';
import '../../domain/compendium_category.dart';

/// Lato dell'icona: 72 su tablet e computer (richiesta 64–80), 52 al telefono.
const double _iconBig = 72;
const double _iconSmall = 52;

class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.category,
    required this.count,
    required this.hasNew,
    required this.onTap,
    this.big = false,
  });

  final CompendiumCategory category;
  final int count;
  final bool hasNew;
  final VoidCallback onTap;

  /// Riquadro grande (tablet e computer): icona più grande.
  final bool big;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final light = Theme.of(context).brightness == Brightness.light;
    final color = categoryColor(category.name, light: light);
    final size = big ? _iconBig : _iconSmall;
    final id = category.iconId;
    final icon = id == null
        ? Icon(Icons.pets, size: size, color: color)
        : id.startsWith('SPL')
        ? SpellIcon(spellId: id, size: size)
        : ItemIcon(itemId: id, size: size);
    final ready = count > 0;
    final name = l10n.compCategoryName(category.name);
    final radius = BorderRadius.circular(AtlasRadius.lg);
    // Misura fissa: testo al massimo al 130 % dentro il riquadro (AtlasLayout.cardMaxTextScale).
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: AtlasLayout.cardMaxTextScale,
      child: Semantics(
        button: true,
        label: '$name, ${ready ? l10n.compEntries(count) : l10n.commonComingSoonShort}',
        child: ExcludeSemantics(
          child: AtlasHover(
            color: color,
            radius: AtlasRadius.lg,
            builder: (context, active) => Material(
              type: MaterialType.transparency,
              child: Ink(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: color.withValues(alpha: active ? .9 : .5)),
                  gradient: RadialGradient(
                    center: const Alignment(0, -.3),
                    radius: .9,
                    colors: [
                      color.withValues(alpha: light ? .18 : .3),
                      p.surface,
                    ],
                  ),
                ),
                child: InkWell(
                  key: Key('category-${category.name}'),
                  borderRadius: radius,
                  onTap: ready ? onTap : () => showComingSoon(context),
                  child: Padding(
                    padding: const EdgeInsets.all(AtlasSpacing.sm),
                    child: Stack(
                      children: [
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // L'icona si rimpicciolisce se il testo è grande (niente tagli).
                              Flexible(
                                child: FittedBox(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: color.withValues(alpha: light ? .25 : .4),
                                          blurRadius: size * .6,
                                        ),
                                      ],
                                    ),
                                    child: Opacity(opacity: ready ? 1 : 0.6, child: icon),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AtlasSpacing.sm),
                              Text(
                                name,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                ready ? '$count' : l10n.commonComingSoonShort,
                                // Al passaggio del mouse l'etichetta si schiarisce.
                                style: AtlasText.subtitle.copyWith(color: active ? p.textPrimary : p.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        if (hasNew) Positioned(right: 0, top: 0, child: const AtlasNewBadge()),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
