// COMPENDIO — riga dell'elenco compatto e dei risultati della ricerca (Q11-3):
// striscia del colore della voce (entry_color.dart), icona, nome, "Liv. 3 · Invocazione", ★ e NEW.
// Alta almeno 56 px (area da toccare ≥ 48). Scritte da entry_labels.dart.
import 'package:flutter/material.dart';
import '../../../core/widgets/feedback/atlas_new_badge.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../domain/compendium_entry.dart';
import '../entry_color.dart';
import '../entry_icon.dart';
import 'entry_labels.dart';
import '../../../core/widgets/common/atlas_hover.dart';

class EntryRow extends StatelessWidget {
  const EntryRow({super.key, required this.entry, required this.onTap, this.favorite = false, this.isNew = false});

  final CompendiumEntry entry;
  final VoidCallback onTap;
  final bool favorite;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final light = Theme.of(context).brightness == Brightness.light;
    final labels = EntryLabels.of(context, entry);
    final band = entryColor(entry, light: light) ?? p.border;
    return Semantics(
      button: true,
      label: labels.spoken(favorite: favorite, isNew: isNew),
      child: ExcludeSemantics(
        child: AtlasHover(
          radius: AtlasRadius.md,
          scale: 1.01,
          child: Material(
            color: p.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AtlasRadius.md),
              side: BorderSide(color: p.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(width: 6, color: band),
                      const SizedBox(width: AtlasSpacing.sm),
                      Center(child: EntryIcon(entry: entry, size: 36)),
                      const SizedBox(width: AtlasSpacing.sm2),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: AtlasSpacing.sm),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                labels.name,
                                style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold),
                              ),
                              // Fuori dall'SRD (30/12/2026): accanto alla riga sotto il nome (a capo se non sta),
                              // mai accanto al nome, a NEW o alla ★.
                              Wrap(spacing: AtlasSpacing.xs, crossAxisAlignment: WrapCrossAlignment.center, children: [
                                Text(labels.subtitle, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
                                if (labels.outsideSrd) const AtlasNewBadge.outsideSrd(),
                              ]),
                            ],
                          ),
                        ),
                      ),
                      if (isNew)
                        const Center(child: AtlasNewBadge()),
                      if (favorite)
                        Padding(
                          padding: const EdgeInsets.only(left: AtlasSpacing.sm),
                          child: Icon(Icons.star, size: 20, color: p.gold),
                        ),
                      const SizedBox(width: AtlasSpacing.md),
                    ],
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
