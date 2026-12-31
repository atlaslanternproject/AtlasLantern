// SCHEDA, PRIVILEGI — una riga chiusa che si apre (disegno "scheda-privilegi", 30/12/2026): icona
// della classe, specie o talento, nome, sotto le scelte fatte (o il livello), e aprendola il testo
// della Biblioteca. I nomi nel testo si toccano come nella Biblioteca (EntryTextScope).
import 'package:flutter/material.dart';
import '../../../../../compendium/domain/compendium_entry.dart';
import '../../../../../compendium/presentation/browse/entry_viewer.dart';
import '../../../../../compendium/presentation/entry_icon.dart';
import '../../../../../compendium/presentation/entry_text.dart';
import '../../../../../compendium/presentation/entry_text_scope.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../core/widgets/cards/atlas_fold_row.dart';

class FeatureRow extends StatelessWidget {
  const FeatureRow({super.key, required this.entry, required this.title, required this.preview, required this.text, this.parts = const [], this.chosen, this.onRemove, this.use});

  final CompendiumEntry entry;
  final String title;
  final String preview;
  final String text;

  /// Testo delle opzioni scelte: (nome, testo).
  final List<(String, String)> parts;

  /// "Scelto: …", ripetuto dentro perché da aperta l'anteprima sparisce.
  final String? chosen;

  /// "Togli il talento": solo per quelli aggiunti a mano dalla Biblioteca (null = niente pulsante).
  final VoidCallback? onRemove;

  /// Usi rimasti e "Usa" (stato di gioco, state/use_button.dart); null = niente.
  final Widget? use;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final strong = AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold);
    return AtlasFoldRow(
      flat: true,
      leading: EntryIcon(entry: entry, size: 32),
      title: title,
      preview: preview,
      badge: use,
      child: EntryTextScope(
        entry: entry,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (chosen != null) ...[Text(chosen!, style: strong.copyWith(color: p.primary)), const SizedBox(height: AtlasSpacing.sm)],
          if (text.isNotEmpty) EntryText(text),
          for (final (name, body) in parts) ...[
            const SizedBox(height: AtlasSpacing.sm),
            Text(name, style: strong),
            const SizedBox(height: AtlasSpacing.xs),
            EntryText(body),
          ],
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Wrap(children: [
              TextButton(onPressed: () => openEntryViewer(context, [entry], 0), child: Text(context.l10n.inventoryOpenLibrary)),
              if (onRemove != null) TextButton(key: const Key('feat-remove'), onPressed: onRemove, child: Text(context.l10n.libraryRemoveFrom('feat'))),
            ]),
          ),
        ]),
      ),
    );
  }
}
