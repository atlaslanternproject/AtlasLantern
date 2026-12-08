// COMPENDIO — riquadro di una categoria all'ingresso (Q11-3, mockup Compendio): icona,
// nome, numero di voci (o "in arrivo" se non ci sono ancora dati) e NEW se dentro c'è
// qualcosa di nuovo. Le categorie in arrivo avvisano al tocco come le altre voci non
// pronte dell'app. Area da toccare grande quanto il riquadro.
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/feedback/coming_soon.dart';
import '../../../core/widgets/icons/item_icon.dart';
import '../../../core/widgets/icons/spell_icon.dart';
import '../../domain/compendium_category.dart';

class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.category,
    required this.count,
    required this.hasNew,
    required this.onTap,
  });

  final CompendiumCategory category;
  final int count;
  final bool hasNew;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final id = category.iconId;
    final icon = id == null
        ? Icon(Icons.pets, size: 48, color: p.primary)
        : id.startsWith('SPL')
        ? SpellIcon(spellId: id, size: 48)
        : ItemIcon(itemId: id, size: 48);
    final ready = count > 0;
    final name = l10n.compCategoryName(category.name);
    return Semantics(
      button: true,
      label: '$name, ${ready ? l10n.compEntries(count) : l10n.commonComingSoonShort}',
      child: ExcludeSemantics(
        child: Material(
          color: p.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AtlasRadius.lg),
            side: BorderSide(color: p.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('category-${category.name}'),
            onTap: ready ? onTap : () => showComingSoon(context),
            child: Padding(
              padding: const EdgeInsets.all(AtlasSpacing.sm),
              child: Stack(
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // L'icona si rimpicciolisce se il testo è grande (niente tagli).
                      Flexible(
                        child: FittedBox(child: Opacity(opacity: ready ? 1 : 0.6, child: icon)),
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
                        style: AtlasText.subtitle.copyWith(color: p.textSecondary),
                      ),
                    ],
                  ),
                  if (hasNew)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.xs),
                        decoration: BoxDecoration(
                          color: p.primary,
                          borderRadius: BorderRadius.circular(AtlasRadius.sm),
                        ),
                        child: Text(
                          l10n.compNew,
                          style: AtlasText.subtitle.copyWith(color: p.onPrimary, fontWeight: FontWeight.bold),
                        ),
                      ),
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
