// COMPENDIO — scheda di una CLASSE a linguette (mockup 28/12/2026 "classe", regola 8 di Yato):
// - Tabella: i dati (entry_facts_card.dart) e la tabella dei livelli 1–20 (class_level_table.dart);
// - Privilegi: "Primo livello e multiclasse" e un privilegio per riga, chiusi, si aprono al tocco;
// - Suppliche / Metamagia: solo se la classe ha opzioni nel testo, una per riga;
// - Sottoclassi: quelle della classe, si aprono nella loro scheda (class_links.dart);
// - Incantesimi: solo per chi lancia incantesimi, divisi per livello (class_links.dart).
// I testi sono IDENTICI a prima: cambia solo come sono disposti (class_text.dart li divide).
// [focus] (ricerca ovunque): apre subito la linguetta e la riga in cui compare la parola.
import 'package:flutter/material.dart';
import '../../core/l10n/l10n_extension.dart';
import '../../core/theme/atlas_palette.dart';
import '../../core/theme/atlas_spacing.dart';
import '../../core/theme/atlas_typography.dart';
import '../../core/widgets/cards/atlas_fold_row.dart';
import '../../rules/rules.dart';
import '../domain/class_text.dart';
import '../domain/compendium_entry.dart';
import 'class_level_table.dart';
import 'class_links.dart';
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
    final optionsName = _optionsName(c, lang) ?? parts.optionsHeading?.title;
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
      Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.xs, children: [
        for (final (t, label) in tabs)
          ChoiceChip(
            key: Key('class-tab-${t.name}'),
            materialTapTargetSize: MaterialTapTargetSize.padded,
            showCheckmark: false,
            label: Text(label),
            selected: t == tab,
            onSelected: (_) => setState(() => _tab = t),
          ),
      ]),
      const SizedBox(height: AtlasSpacing.sm),
      ...switch (tab) {
        ClassTab.table => [EntryFactsCard(entry: e, nameOf: widget.nameOf), ClassLevelTable(data: e.data)],
        ClassTab.features => _rows([
            (l10n.classIntroTitle, null, parts.intro, 'intro'),
            for (final s in parts.features) (s.title, '${s.level}°', s.bodyOf(text), s.key),
          ]),
        ClassTab.options => [
            if (parts.optionsIntro.isNotEmpty)
              Padding(padding: const EdgeInsets.only(bottom: AtlasSpacing.sm), child: EntryText(parts.optionsIntro)),
            ..._rows([for (final s in parts.options) (s.title, null, s.bodyOf(text), s.key)]),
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

  /// Nome della linguetta delle opzioni: il privilegio con più opzioni (Suppliche occulte, Metamagia).
  String? _optionsName(ClassData? c, String lang) {
    if (c == null) return null;
    final withOptions = c.choices.where((ch) => ch.options.isNotEmpty).toList()
      ..sort((a, b) => b.options.length.compareTo(a.options.length));
    final code = withOptions.firstOrNull?.feature;
    final f = c.features.where((f) => f.code == code).firstOrNull;
    return f == null ? null : f.name[lang] ?? f.name['en'];
  }
}
