// COMPENDIO — il "?" del glossario (29/12/2026, disegno 03_biblioteca/glossario): UNICO componente
// che spiega un termine di regola. Pulsante 48×48 con l'icona Aiuto in azzurro e il nome per i
// lettori di schermo ("Che cos'è: Tiro salvezza?"); apre il pop-up comune (AtlasPopup) con il
// nome del termine, la definizione (glossary.dart) e, se il termine ha una voce sua, "Apri la voce".
// Funziona senza rete: i termini sono nei pacchetti dentro l'app.
// Si usa nei dati delle carte, nella scheda e nella creazione guidata con un codice di GlossaryTerm.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../core/widgets/icons/atlas_icon.dart';
import '../../domain/compendium_entry.dart';
import '../../domain/glossary.dart';
import '../../providers/compendium_providers.dart';
import '../browse/entry_viewer.dart';
import '../entry_text.dart';

/// Misura dell'icona dentro l'area toccabile (se troppo grande: cambiare qui).
const double _iconSize = 22;

class GlossaryHelpButton extends ConsumerWidget {
  const GlossaryHelpButton({super.key, required this.termId});

  /// Codice del termine (GlossaryTerm.savingThrow…).
  final String termId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = Localizations.localeOf(context).languageCode;
    final byId = _visible(ref);
    final term = byId[termId];
    // Termine non visibile (pacchetti non ancora letti): niente "?" invece di un pulsante vuoto.
    if (term == null) return const SizedBox.shrink();
    final name = term.displayName(lang);
    return SizedBox.square(
      dimension: AtlasLayout.minTouchTarget,
      child: IconButton(
        key: Key('glossary-help-$termId'),
        tooltip: context.l10n.glossaryHelpLabel(name),
        onPressed: () => showGlossaryTerm(context, term, byId),
        icon: AtlasIcon(AtlasIcons.setHelp, size: _iconSize, color: context.atlas.primary),
      ),
    );
  }
}

Map<String, CompendiumEntry> _visible(WidgetRef ref) =>
    {for (final e in ref.watch(visibleCompendiumProvider).value ?? const <CompendiumEntry>[]) e.id: e};

/// Pop-up della definizione di [term] (anche dalla pagina Glossario).
Future<void> showGlossaryTerm(BuildContext context, CompendiumEntry term, Map<String, CompendiumEntry> visible) {
  final l10n = context.l10n;
  final lang = Localizations.localeOf(context).languageCode;
  final refId = glossaryRef(term);
  final target = refId == null ? null : visible[refId];
  final text = glossaryDefinition(term, target, lang);
  return showAtlasPopup<void>(
    context,
    (popup) => AtlasPopup(
      iconAsset: AtlasIcons.setHelp,
      title: term.displayName(lang),
      content: EntryText(text ?? l10n.compTextComing),
      actions: [
        if (target != null)
          TextButton(
            key: const Key('glossary-open-entry'),
            onPressed: () {
              Navigator.pop(popup);
              openEntryViewer(context, [target], 0);
            },
            child: Text(l10n.glossaryOpenEntry(target.displayName(lang))),
          ),
        AtlasPopupButton(text: l10n.commonUnderstood, onPressed: () => Navigator.pop(popup)),
      ],
    ),
  );
}
