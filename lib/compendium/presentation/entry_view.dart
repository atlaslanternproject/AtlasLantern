// COMPENDIO — scheda di una voce (08/12/2026), UNICA per la revisione e, dopo, per
// il compendio di tutti:
// - icona (incantesimi), nome nella lingua scelta + nome inglese, codice e versione;
// - dati di regola (entry_facts.dart);
// - testo: italiano se c'è; altrimenti "Testo italiano in arrivo" + testo inglese
//   SRD 5.2 (Questionario 9); "Ai livelli superiori" se presente;
// - Q11-3: riga "Cambiato rispetto al 2014" se i dati la hanno (data.changed2014,
//   testo per lingua o testo unico).
// - 22/12/2026: data.unofficialText = lingue con una traduzione NON ufficiale (es. ["it"] per
//   Furtività e Sopravvivenza, che mancano nell'SRD italiano): sotto il testo la dicitura.
// - 23/12/2026: nomi delle voci collegate da [nameOf] (entryNamesIn); armi e armature senza
//   testo SRD (solo tabella): niente riquadro del testo.
// - 24/12/2026: sotto un incantesimo con dati di tiro, "Tira dalla carta" (spell/spell_roll_section.dart).
// - 24/12/2026: testo con tabelle vere (entry_text.dart, componente comune AtlasTable).
// - 24/12/2026: per una classe la tabella dei livelli 1–20 tra i dati e il testo (class_level_table.dart).
// - 28/12/2026 (mockup): una CLASSE si mostra a linguette (class_view.dart: Tabella, Privilegi,
//   Suppliche/Metamagia, Sottoclassi, Incantesimi), con gli stessi testi; il riquadro dei dati è
//   in entry_facts_card.dart (estratto da qui senza cambiarlo).
// - 29/12/2026: un termine del GLOSSARIO mostra la sua definizione (glossary/glossary_view.dart).
// - 29/12/2026: un MOSTRO mostra la sua scheda (monster/monster_view.dart).
// - 29/12/2026: una tabella da tirare (Monili) ha il pulsante Tira (equipment/roll_table_section.dart).
// - 29/12/2026: la voce generale dei piani (solo pacchetto privato) ha la mappa del Multiverso
//   sopra i dati e il testo (plane/multiverse_map_section.dart; senza i file privati non si vede).
// Colori, spazi e caratteri dai token del tema.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/l10n_extension.dart';
import '../../core/theme/atlas_palette.dart';
import '../../core/theme/atlas_spacing.dart';
import '../../core/theme/atlas_typography.dart';
import '../../core/widgets/cards/atlas_card.dart';
import '../../core/widgets/feedback/atlas_new_badge.dart';
import 'class_view.dart';
import 'glossary/glossary_view.dart';
import 'monster/linked_creatures.dart';
import 'monster/monster_view.dart';
import '../domain/monster.dart' show monsterType;
import '../domain/glossary.dart';
import 'entry_facts_card.dart';
import 'entry_icon.dart';
import '../domain/compendium_entry.dart';
import 'entry_facts.dart' show EntryName;
import 'entry_text.dart';
import 'entry_text_scope.dart';
import 'equipment/roll_table_section.dart';
import 'plane/multiverse_map_section.dart';
import 'spell/spell_roll_section.dart';

/// Dimensione dell'icona nella scheda (se troppo grande: cambiare qui).
const double _iconSize = 64;

class EntryView extends ConsumerWidget {
  const EntryView({super.key, required this.entry, this.nameOf, this.focus});

  final CompendiumEntry entry;

  /// Nomi delle voci collegate (proprietà, munizioni…): li dà la pagina, solo tra le voci
  /// che chi guarda può vedere (le bozze restano nascoste agli ospiti).
  final EntryName? nameOf;

  /// Parte del testo da aprire subito (ricerca ovunque, 28/12/2026: chiave di class_text.dart).
  final String? focus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final e = entry;
    final muted = AtlasText.body.copyWith(color: context.atlas.textMuted);
    final body = AtlasText.body.copyWith(color: context.atlas.textPrimary);
    final bold = body.copyWith(fontWeight: FontWeight.bold);
    final itName = e.name['it'] ?? '';
    final text = e.textIn(lang);
    final english = e.textIn('en');
    final unofficial = (e.data['unofficialText'] as List?)?.contains(lang) == true;
    final higher = e.higherLevels[lang]?.isNotEmpty == true ? e.higherLevels[lang] : e.higherLevels['en'];
    // Armi e armature non hanno un testo nell'SRD (solo la tabella): niente "Testo in arrivo".
    final noText = text == null && english == null && (e.type == 'weapon' || e.type == 'armor');
    Widget rich(String t) => EntryText(t);
    // 29/12/2026 (Parte 7): ogni testo qui sotto sa di quale voce è (nomi toccabili, misure).
    return EntryTextScope(entry: e, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AtlasCard(
        child: Row(children: [
          EntryIcon(entry: e, size: _iconSize),
          const SizedBox(width: AtlasSpacing.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(e.displayName(lang), style: AtlasText.sectionTitle.copyWith(color: context.atlas.textPrimary)),
              if (itName.isEmpty) Text(l10n.compItalianNameMissing, style: muted.copyWith(color: context.atlas.warning)),
              if (lang != 'en') Text(e.name['en'] ?? '', style: muted),
              Text(l10n.compVersion(e.id, e.version), style: muted),
              // Fuori dall'SRD (30/12/2026): solo per la fonte privata, sotto codice e versione.
              if (e.source == EntrySource.privato) const AtlasNewBadge.outsideSrd(),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: AtlasSpacing.md),
      // Classi (28/12/2026): linguette al posto di dati, tabella e testo unico.
      if (e.type == 'class') ...[
        ClassView(entry: e, nameOf: nameOf, focus: focus),
      ] else if (e.type == monsterType) ...[
        // Mostri e creature (29/12/2026): la loro scheda (monster/monster_view.dart).
        MonsterView(entry: e),
      ] else if (e.type == glossaryType) ...[
        // Glossario (29/12/2026): la definizione, letta dalla voce richiamata se c'è.
        GlossaryView(entry: e),
      ] else ...[
      if (e.type == 'plane' && e.data['group'] == 'overview') const MultiverseMapSection(),
      EntryFactsCard(entry: e, nameOf: nameOf),
      if (!noText) const SizedBox(height: AtlasSpacing.md),
      if (!noText)
      AtlasCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (text != null) ...[
            rich(text),
            if (unofficial) ...[
              const SizedBox(height: AtlasSpacing.sm),
              Text(l10n.compUnofficialText, style: muted.copyWith(fontStyle: FontStyle.italic)),
            ],
          ]
          else if (english != null) ...[
            Text(l10n.compItalianComing, style: muted.copyWith(fontStyle: FontStyle.italic)),
            const SizedBox(height: AtlasSpacing.sm),
            rich(english),
          ] else
            Text(l10n.compTextComing, style: muted),
          if (higher != null && higher.isNotEmpty) ...[
            const SizedBox(height: AtlasSpacing.md),
            Text(l10n.compHigherLevels, style: bold),
            rich(higher),
          ],
        ]),
      ),
      if (e.type == 'spell') SpellRollSection(spell: e),
      RollTableSection(entry: e),
      // Creature che la citano (richiamataDa), solo tra quelle visibili (29/12/2026).
      LinkedCreatures(targetId: e.id),
      ],
    ]));
  }
}

/// Nomi nella lingua [lang] delle voci di [entries] (per [EntryView.nameOf]).
EntryName entryNamesIn(Iterable<CompendiumEntry> entries, String lang) {
  final byId = {for (final e in entries) e.id: e};
  return (id) => byId[id]?.displayName(lang);
}
