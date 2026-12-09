// REVISIONE COMPENDIO — una riga dell'elenco (08/12/2026): icona (incantesimi), nome
// nella lingua scelta, nome inglese, codice e stato con parola + icona (mai solo
// colore). Area toccabile di almeno 48 px.
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../entry_icon.dart';
import '../../data/review_store.dart';
import '../../domain/compendium_entry.dart';

/// Dimensione dell'icona nell'elenco.
const double _iconSize = 40;

class ReviewEntryTile extends StatelessWidget {
  const ReviewEntryTile({super.key, required this.entry, required this.status, required this.pending, required this.onTap});

  final CompendiumEntry entry;

  /// Stato attuale (review_logic.effectiveStatus): 'approvata', 'da_correggere' o null.
  final String? status;

  /// Decisione sul dispositivo non ancora riportata in reviews.json.
  final bool pending;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final e = entry;
    String word(String w) => pending ? l10n.reviewStatusPending(w) : w;
    final (IconData icon, String label, Color color) = switch (status) {
      reviewApproved => (pending ? Icons.check_circle_outline : Icons.verified_outlined, word(l10n.reviewStatusApproved), context.atlas.success),
      reviewToFix => (Icons.build_outlined, word(l10n.reviewFilterToFix), context.atlas.warning),
      _ => (Icons.edit_note, l10n.reviewStatusDraft, context.atlas.textMuted),
    };
    return Material(
      color: context.atlas.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AtlasRadius.md),
        side: BorderSide(color: context.atlas.border),
      ),
      child: ListTile(
        minTileHeight: AtlasLayout.minTouchTarget,
        contentPadding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.md),
        leading: EntryIcon(entry: e, size: _iconSize),
        title: Text(e.displayName(lang), style: TextStyle(color: context.atlas.textPrimary)),
        // Stato come parola nel sottotitolo (va a capo sul telefono) + icona a destra.
        subtitle: Text.rich(TextSpan(children: [
          TextSpan(text: '${e.id} · ${e.name['en'] ?? ''} · ', style: TextStyle(color: context.atlas.textMuted)),
          TextSpan(text: label, style: TextStyle(color: color)),
        ])),
        trailing: Icon(icon, color: color, semanticLabel: label),
        onTap: onTap,
      ),
    );
  }
}
