// REVISIONE COMPENDIO — una riga dell'elenco (08/12/2026): icona (incantesimi), nome
// nella lingua scelta, nome inglese, codice e stato con parola + icona (mai solo
// colore). Area toccabile di almeno 48 px.
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/widgets/icons/spell_icon.dart';
import '../../data/review_store.dart';
import '../../domain/compendium_entry.dart';

/// Dimensione dell'icona nell'elenco.
const double _iconSize = 40;

class ReviewEntryTile extends StatelessWidget {
  const ReviewEntryTile({super.key, required this.entry, required this.review, required this.onTap});

  final CompendiumEntry entry;
  final EntryReview? review;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final e = entry;
    final r = review;
    final (IconData icon, String status, Color color) = switch (r?.status) {
      reviewApproved => (Icons.check_circle_outline, l10n.reviewStatusPending(l10n.reviewStatusApproved), context.atlas.success),
      reviewToFix => (Icons.build_outlined, l10n.reviewStatusPending(l10n.reviewFilterToFix), context.atlas.warning),
      _ when e.isApproved => (Icons.verified_outlined, l10n.reviewStatusApproved, context.atlas.success),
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
        leading: e.type == 'spell'
            ? SpellIcon(spellId: e.id, size: _iconSize)
            : Icon(Icons.shield_outlined, color: context.atlas.primary),
        title: Text(e.displayName(lang), style: TextStyle(color: context.atlas.textPrimary)),
        // Stato come parola nel sottotitolo (va a capo sul telefono) + icona a destra.
        subtitle: Text.rich(TextSpan(children: [
          TextSpan(text: '${e.id} · ${e.name['en'] ?? ''} · ', style: TextStyle(color: context.atlas.textMuted)),
          TextSpan(text: status, style: TextStyle(color: color)),
        ])),
        trailing: Icon(icon, color: color, semanticLabel: status),
        onTap: onTap,
      ),
    );
  }
}
