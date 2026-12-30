// COMPENDIO — carta di una voce nella griglia (Q11-3, mockup Incantesimi):
// cornice del colore della voce (entry_color.dart: scuola, tipo di danno, rarità o
// categoria dell'oggetto; le altre voci hanno il bordo del tema), livello o "Trucchetto" e sotto il nome della scuola (sempre scritto),
// icona al centro, nome, componenti in basso; ★ se preferito, NEW finché non si apre.
// Fuori dall'SRD (30/12/2026): sulla riga dei componenti in basso, la carta non si allunga.
// Al tocco si rimpicciolisce appena (come il mockup), fermo con "Riduci animazioni".
// Misure: se la carta è troppo stretta o alta cambiare entryCardExtent/entryCardHeight.
import 'package:flutter/material.dart';
import '../../../core/widgets/feedback/atlas_new_badge.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../domain/compendium_entry.dart';
import '../entry_color.dart';
import '../entry_icon.dart';
import 'entry_labels.dart';
import '../../../core/widgets/common/atlas_hover.dart';

/// Larghezza massima di una carta e altezza (prima dell'ingrandimento del testo).
const double entryCardExtent = 172;
const double entryCardHeight = 226;

class EntryCard extends StatelessWidget {
  const EntryCard({super.key, required this.entry, required this.favorite, required this.isNew, required this.onTap});

  final CompendiumEntry entry;
  final bool favorite;
  final bool isNew;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final light = Theme.of(context).brightness == Brightness.light;
    final frame = entryColor(entry, light: light) ?? p.border;
    final small = AtlasText.subtitle.copyWith(color: p.textSecondary);
    final labels = EntryLabels.of(context, entry);
    // Misura fissa: testo al massimo al 130 % dentro la carta (AtlasLayout.cardMaxTextScale).
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: AtlasLayout.cardMaxTextScale,
      child: Semantics(
        button: true,
        label: labels.spoken(favorite: favorite, isNew: isNew),
        child: ExcludeSemantics(
          child: AtlasHover(
            radius: AtlasRadius.md,
            child: Material(
              color: p.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AtlasRadius.md),
                side: BorderSide(color: frame, width: 2.5),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(AtlasSpacing.sm),
                  child: Stack(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Livello e scuola su due righe (a 3 colonne non stanno su una);
                          // con il testo grande si accorciano (…), non escono.
                          Text(
                            labels.levelShort,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: small.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text(labels.school, maxLines: 1, style: small, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: AtlasSpacing.xs),
                          Expanded(
                            child: Center(child: EntryIcon(entry: entry, size: 64)),
                          ),
                          Text(
                            labels.name,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AtlasText.body.copyWith(
                              color: p.textPrimary,
                              fontWeight: FontWeight.bold,
                              height: 1.2,
                            ),
                          ),
                          // Se non stanno sulla stessa riga l'etichetta va sotto: l'icona cede il posto.
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: AtlasSpacing.xs,
                            children: [
                              if (labels.components.isNotEmpty || !labels.outsideSrd)
                                Text(labels.components, maxLines: 1, overflow: TextOverflow.ellipsis, style: small),
                              if (labels.outsideSrd) const AtlasNewBadge.outsideSrd(small: true),
                            ],
                          ),
                        ],
                      ),
                      if (favorite)
                        Positioned(
                          right: 0,
                          top: AtlasSpacing.xxl, // sotto livello e scuola, accanto all'icona
                          child: Icon(Icons.star, size: 18, color: p.gold),
                        ),
                      if (isNew) Positioned(left: 0, top: AtlasSpacing.xxl, child: const AtlasNewBadge()),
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
