// COMPENDIO — scheda di un MOSTRO o di una CREATURA (29/12/2026, Parte 4, disegno
// "03_biblioteca/mostro"): sottotitolo (tipo, taglia, allineamento) e grado di sfida; tre
// riquadri CA, PF, Velocità (+ Iniziativa); tabella delle caratteristiche con valore,
// modificatore e tiro salvezza (componente comune AtlasTable); abilità, difese, sensi e lingue;
// Tratti, Azioni (con Tira dove c'è un attacco o un danno), Azioni bonus, Reazioni; "Usi nel
// gioco" (Forma selvatica, famiglio…). Testi nella lingua scelta (data.en per l'inglese, se c'è).
// Usato da entry_view.dart al posto di dati e testo. Colori, spazi e caratteri dai token del tema.
// Differenza dal disegno: niente "Aggiungi a un incontro" (gli incontri non sono in questa tappa).
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/cards/atlas_card.dart';
import '../../../core/widgets/tables/atlas_table.dart';
import '../../domain/compendium_entry.dart';
import '../../domain/monster.dart';
import 'monster_sections.dart';

/// Chiavi delle caratteristiche nei dati e codici AST (FOR… CAR).
const List<(String, String)> _abilities = [
  ('For', 'AST001'), ('Des', 'AST002'), ('Cos', 'AST003'), ('Int', 'AST004'), ('Sag', 'AST005'), ('Car', 'AST006'),
];

class MonsterView extends StatelessWidget {
  const MonsterView({super.key, required this.entry});

  final CompendiumEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final e = entry;
    final d = e.data;
    String? f(String k) => switch (monsterField(e, k, lang)) { final String s when s.trim().isNotEmpty => s, _ => null };
    final body = AtlasText.body.copyWith(color: context.atlas.textPrimary);
    final bold = body.copyWith(fontWeight: FontWeight.bold);
    final accent = AtlasText.body.copyWith(color: context.atlas.primary);
    final abilities = (d['caratteristiche'] as Map?) ?? const {};
    String cell(String k, String sub) => '${(abilities[k] as Map?)?[sub] ?? '—'}';
    final hp = d['dadiVita'] == null ? '${d['pf']}' : '${d['pf']} (${d['dadiVita']})';
    final rows = <(String, String)>[
      if (d['iniziativa'] != null) (l10n.monsterInitiative, '${d['iniziativa']} (${d['iniziativaPassiva'] ?? '—'})'),
      if (f('abilità') case final s?) (l10n.monsterSkills, s),
      if (f('resistenze') case final s?) (l10n.monsterResistances, s),
      if (f('vulnerabilità') case final s?) (l10n.monsterVulnerabilities, s),
      if (f('immunità') case final s?) (l10n.monsterImmunities, s),
      if (f('attrezzatura') case final s?) (l10n.monsterGear, s),
      if (f('sensi') case final s?) (l10n.monsterSenses, s),
      if (f('lingue') case final s?) (l10n.monsterLanguages, s),
      (l10n.monsterCr, l10n.monsterCrValue('${d['gs'] ?? '—'}', '${d['pe'] ?? '—'}', '${d['bc'] ?? '—'}')),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (f('descrizione') case final s?)
        Text(s, key: const Key('monster-type'), style: accent),
      const SizedBox(height: AtlasSpacing.md),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: _Tile('${d['ca'] ?? '—'}', l10n.monsterAc)),
        const SizedBox(width: AtlasSpacing.sm),
        Expanded(child: _Tile(hp, l10n.monsterHp)),
        const SizedBox(width: AtlasSpacing.sm),
        Expanded(child: _Tile(f('velocita') ?? '—', l10n.monsterSpeed)),
      ]),
      const SizedBox(height: AtlasSpacing.md),
      AtlasCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l10n.monsterAbilities, style: AtlasText.sectionTitle.copyWith(color: context.atlas.textPrimary)),
          const SizedBox(height: AtlasSpacing.sm),
          AtlasTable(
            header: ['', for (final (_, code) in _abilities) l10n.ruleAbilityAbbr(code)],
            rows: [
              [l10n.monsterScore, for (final (k, _) in _abilities) '${cell(k, 'valore')} (${cell(k, 'mod')})'],
              [l10n.monsterSave, for (final (k, _) in _abilities) cell(k, 'ts')],
            ],
          ),
        ]),
      ),
      const SizedBox(height: AtlasSpacing.md),
      AtlasCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: AtlasSpacing.xs),
              child: Text.rich(TextSpan(style: body, children: [
                TextSpan(text: l10n.compFactLabel(label), style: bold),
                TextSpan(text: value),
              ])),
            ),
        ]),
      ),
      MonsterSections(entry: e),
    ]);
  }
}

/// Riquadro con un numero grande e la sua etichetta (CA, PF, Velocità).
class _Tile extends StatelessWidget {
  const _Tile(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => AtlasCard(
        child: Column(children: [
          Text(value, textAlign: TextAlign.center, style: AtlasText.sectionTitle.copyWith(color: context.atlas.textPrimary)),
          Text(label, textAlign: TextAlign.center, style: AtlasText.body.copyWith(color: context.atlas.textMuted)),
        ]),
      );
}
