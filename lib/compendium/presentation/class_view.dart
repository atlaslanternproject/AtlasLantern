// COMPENDIO — scheda di una CLASSE a linguette (mockup 28/12/2026 "classe", regola 8 di Yato):
// - Tabella: prima la tabella dei livelli 1–20 (class_level_table.dart), poi i dati in una riga
//   chiusa "Dati della classe" (29/12/2026): la scelta delle opzioni dice solo quante e "vedi …";
// - Privilegi: "Primo livello e multiclasse" e un privilegio per riga, chiusi, si aprono al tocco;
// - Suppliche / Metamagia: solo se la classe ha opzioni nel testo, una per riga;
// - Sottoclassi: quelle della classe, si aprono nella loro scheda (class_links.dart);
// - Incantesimi: solo per chi lancia incantesimi, divisi per livello (class_links.dart).
// I testi sono IDENTICI a prima: cambia solo come sono disposti (class_text.dart li divide).
// [focus] (ricerca ovunque): apre subito la linguetta e la riga in cui compare la parola.
// Linguette in una riga sola che scorre di lato se non ci sta (29/12/2026).
import 'package:flutter/material.dart';
import '../../core/l10n/l10n_extension.dart';
import '../../core/theme/atlas_palette.dart';
import '../../core/theme/atlas_spacing.dart';
import '../../core/theme/atlas_typography.dart';
import '../../core/widgets/cards/atlas_fold_row.dart';
import '../../rules/rules.dart';
import '../domain/class_text.dart';
import '../domain/compendium_entry.dart';
import 'class_facts.dart';
import 'class_level_table.dart';
import 'class_links.dart';
import 'monster/linked_creatures.dart';
import 'entry_facts.dart' show EntryName;
import 'entry_facts_card.dart';
import 'entry_text.dart';

enum ClassTab { table, features, options, subclasses, spells }

/// Linguetta da aprire per la parte [focus] del testo (null = Tabella).
ClassTab classTabFor(String? focus) => switch (focus) {
      final f? when f.startsWith('feature-') => ClassTab.features,
      final f? when f.startsWith('option') => ClassTab.options,
      _ => ClassTab.table,
    };

class ClassView extends StatefulWidget {
  const ClassView({super.key, required this.entry, this.nameOf, this.focus});

  final CompendiumEntry entry;
  final EntryName? nameOf;
  final String? focus;

  @override
  State<ClassView> createState() => _ClassViewState();
}

class _ClassViewState extends State<ClassView> {
  late ClassTab _tab = classTabFor(widget.focus);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final e = widget.entry;
    final c = ClassData.fromData(e.data);
    final text = e.textIn(lang) ?? e.textIn('en') ?? '';
    final parts = splitClassText(text);
    final optionsFeature = _optionsFeature(c);
    final optionsName = _featureName(c, optionsFeature, lang) ?? parts.optionsHeading?.title;
    final tabs = [
      (ClassTab.table, l10n.classTabTable),
      (ClassTab.features, l10n.classTabFeatures),
      if (parts.options.isNotEmpty) (ClassTab.options, optionsName ?? ''),
      (ClassTab.subclasses, l10n.classTabSubclasses),
      if (c?.spellcasting != null) (ClassTab.spells, l10n.classTabSpells),
    ];
    final tab = tabs.any((t) => t.$1 == _tab) ? _tab : ClassTab.table;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (e.textIn(lang) == null)
        Padding(
          padding: const EdgeInsets.only(bottom: AtlasSpacing.sm),
          child: Text(l10n.compItalianComing, style: AtlasText.body.copyWith(color: context.atlas.textMuted, fontStyle: FontStyle.italic)),
        ),
      SingleChildScrollView(
        key: const Key('class-tabs'),
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final (t, label) in tabs) ...[
            if (t != tabs.first.$1) const SizedBox(width: AtlasSpacing.sm),
            ChoiceChip(
            key: Key('class-tab-${t.name}'),
            materialTapTargetSize: MaterialTapTargetSize.padded,
            showCheckmark: false,
            label: Text(label),
            selected: t == tab,
            onSelected: (_) => setState(() => _tab = t),
          ),
          ],
        ]),
      ),
      const SizedBox(height: AtlasSpacing.sm),
      ...switch (tab) {
        ClassTab.table => [
            ClassLevelTable(data: e.data),
            const SizedBox(height: AtlasSpacing.sm),
            AtlasFoldRow(
              key: const Key('class-row-data'),
              title: l10n.classDataTitle,
              preview: c == null ? null : l10n.classDataPreview(c.hitDie),
              child: EntryFactsCard(
                entry: e,
                card: false,
                facts: classFacts(l10n, e, lang, widget.nameOf ?? (_) => null,
                    optionsFeature: parts.options.isEmpty ? null : optionsFeature, optionsTab: optionsName),
              ),
            ),
          ],
        ClassTab.features => _rows([
            (l10n.classIntroTitle, null, parts.intro, 'intro'),
            for (final s in parts.features) (s.title, '${s.level}°', s.bodyOf(text), s.key),
          ]),
        ClassTab.options => [
            if (parts.optionsIntro.isNotEmpty)
              Padding(padding: const EdgeInsets.only(bottom: AtlasSpacing.sm), child: EntryText(parts.optionsIntro)),
            ..._rows([for (final s in parts.options) (s.title, null, s.bodyOf(text), s.key)]),
            // Creature collegate (29/12/2026): es. una forma di famiglio del pacchetto privato.
            LinkedCreatures(targetId: e.id),
          ],
        ClassTab.subclasses => [ClassSubclassList(classEntry: e, subclassLevel: c?.subclassLevel)],
        ClassTab.spells => [ClassSpellList(classEntry: e)],
      },
    ]);
  }

  /// Righe chiuse: (titolo, livello, testo, chiave). Anteprima = primo paragrafo senza "**".
  List<Widget> _rows(List<(String, String?, String, String)> rows) => [
        for (final (title, level, body, key) in rows) ...[
          AtlasFoldRow(
            key: Key('class-row-$key'),
            title: title,
            leading: level == null ? null : AtlasLevelBadge(level),
            preview: body.split('\n\n').first.replaceAll('**', ''),
            initiallyOpen: key == widget.focus,
            child: EntryText(body),
          ),
          const SizedBox(height: AtlasSpacing.sm),
        ],
      ];

  /// Privilegio della linguetta delle opzioni: quello con più opzioni (Suppliche occulte, Metamagia).
  String? _optionsFeature(ClassData? c) {
    if (c == null) return null;
    final withOptions = c.choices.where((ch) => ch.options.isNotEmpty).toList()
      ..sort((a, b) => b.options.length.compareTo(a.options.length));
    return withOptions.firstOrNull?.feature;
  }

  String? _featureName(ClassData? c, String? code, String lang) {
    final f = c?.features.where((f) => f.code == code).firstOrNull;
    return f == null ? null : f.name[lang] ?? f.name['en'];
  }
}
