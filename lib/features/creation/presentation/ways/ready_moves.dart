// CREAZIONE — i riquadri della pagina di un personaggio pronto (disegno "pronto", 30/12/2026):
// le sei caratteristiche, "Come si gioca, in tre mosse" e "Cosa porta con sé". Le frasi delle
// mosse sono testi fissi tradotti; i numeri li calcola creation_attacks.dart. Dove non ci sono
// numeri la riga sotto spiega la mossa (creationReadyMoveNote, verificata sul testo SRD 5.2). Di
// ciò che porta si vedono le prime cose, il resto in una riga chiusa.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/cards/atlas_fold_row.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../rules/rules.dart';
import '../../domain/creation_attacks.dart';
import '../../domain/creation_inventory.dart';
import '../../domain/creation_numbers.dart';
import '../../domain/creation_options.dart';
import '../../domain/creation_view.dart';
import '../creation_ability_card.dart';
import '../creation_equipment_list.dart';
import '../creation_names.dart';
import '../creation_theme.dart';

/// Voce del glossario con il nome "Colpo senz'armi".
const String _unarmedId = 'GLO148';

/// Cose che si vedono subito in "Cosa porta con sé" (disegno "pronto").
const int _gearShown = 3;

/// Mosse che curano: cuore al posto dello scudo.
const Set<String> _healMoves = {'CLS005_2', 'CLS009_2'};

/// Larghezza minima di una caratteristica: sei in fila, poi tre, poi due.
const double _scoreMin = 48;

class ReadyScores extends StatelessWidget {
  const ReadyScores({super.key, required this.view});

  final CreationView view;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final l10n = context.l10n;
    final primary = view.cls == null ? const <String>[] : playedPrimary(view.cls!, view.scores);
    return LayoutBuilder(builder: (context, c) {
      const gap = AtlasSpacing.sm;
      final fit = ((c.maxWidth + gap) / (_scoreMin * MediaQuery.textScalerOf(context).scale(1) + gap)).floor();
      final columns = fit >= 6 ? 6 : (fit >= 3 ? 3 : 2);
      final width = (c.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(spacing: gap, runSpacing: gap, children: [
        for (final a in Ast.values)
          if (view.scores[a.code] case final score?)
            Semantics(
              label: '${l10n.ruleAbilityName(a.code)} $score, ${l10n.creationModifier(signedNumber(abilityModifier(score)))}',
              excludeSemantics: true,
              child: Container(
                width: width,
                padding: const EdgeInsets.symmetric(vertical: AtlasSpacing.sm),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(AtlasRadius.md),
                  border: Border.all(color: primary.contains(a.code) ? p.gold : p.border),
                ),
                child: Column(children: [
                  Text(l10n.ruleAbilityAbbr(a.code), style: AtlasText.subtitle.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold)),
                  Text('$score', style: AtlasText.sectionTitle.copyWith(color: primary.contains(a.code) ? p.gold : p.textPrimary)),
                  Text(signedNumber(abilityModifier(score)), style: AtlasText.subtitle.copyWith(color: p.primary)),
                ]),
              ),
            ),
      ]);
    });
  }
}

class _Titled extends StatelessWidget {
  const _Titled({required this.icon, required this.title, required this.children});

  final String icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    return CreationCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          AtlasIcon(icon, color: p.primary),
          const SizedBox(width: AtlasSpacing.sm),
          Expanded(child: Text(title, style: AtlasText.optionTitle.copyWith(color: p.textPrimary).withTitleFont(context))),
        ]),
        const SizedBox(height: AtlasSpacing.xs),
        ...children,
      ]),
    );
  }
}

class ReadyMoves extends StatelessWidget {
  const ReadyMoves({super.key, required this.view, required this.moves});

  final CreationView view;

  /// Voce del compendio di ogni mossa ('' = nessuna).
  final List<String> moves;

  /// "Spadone: +5 per colpire, 2d6 + 3 taglienti" (null = niente numeri).
  String? _numbers(BuildContext context, CreationNames names, String id, MoveNumbers? n) {
    final l10n = context.l10n;
    if (n == null) return null;
    final dice = n.dice == null ? null : '${n.dice}${n.modifier == 0 ? '' : ' ${n.modifier > 0 ? '+' : '−'} ${n.modifier.abs()}'}';
    final parts = [
      if (n.hit != null) l10n.creationMoveHit(signedNumber(n.hit!)),
      if (n.dc != null) l10n.creationMoveDc(n.dc!, l10n.ruleAbilityName(n.save!)),
      if (dice != null)
        n.heal ? l10n.creationMoveHeal(dice) : (n.damage == null ? l10n.creationMoveDamage(dice) : l10n.creationMoveDamageType(dice, names.entry(n.damage!).toLowerCase())),
    ];
    return l10n.creationMoveLine(names.entry(id), parts.join(', '));
  }

  /// Righe dei numeri di una mossa: la voce e, con un'arma da mischia di chi ha Arti marziali
  /// (REG148), anche il colpo senz'armi.
  List<String> _lines(BuildContext context, CreationNames names, String id) => [
        ?_numbers(context, names, id, id.isEmpty ? null : moveNumbers(view, id)),
        if (view.catalog.entry(id, 'weapon') != null) ?_numbers(context, names, _unarmedId, unarmedNumbers(view)),
      ];

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final l10n = context.l10n;
    final names = CreationNames.of(context, view.catalog);
    String move(int i) => '${view.draft.classId}_${i + 1}';
    List<String> under(int i, String id) {
      final numbers = _lines(context, names, id), note = l10n.creationReadyMoveNote(move(i));
      return numbers.isEmpty && note.isNotEmpty ? [note] : numbers;
    }

    return _Titled(icon: AtlasIcons.setFavorites, title: l10n.creationMovesTitle, children: [
      for (final (i, id) in moves.indexed) ...[
        if (i > 0) Divider(height: 1, color: p.border),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AtlasSpacing.sm),
          child: Row(children: [
            SizedBox(width: 32, child: Center(child: id.isEmpty ? Icon(_healMoves.contains(move(i)) ? Icons.favorite_border : Icons.shield_outlined, color: p.primary) : equipmentIcon(names, id, 32))),
            const SizedBox(width: AtlasSpacing.sm2),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l10n.creationReadyMove(move(i)),
                    style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold, height: 1.2)),
                for (final t in under(i, id)) Text(t, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
              ]),
            ),
          ]),
        ),
      ],
    ]);
  }
}

class ReadyGear extends StatelessWidget {
  const ReadyGear({super.key, required this.view});

  final CreationView view;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final names = CreationNames.of(context, view.catalog);
    String name(EquipmentLine l) => l.id != null ? names.entry(l.id!) : (l.name[names.lang] ?? l.name['en'] ?? '');
    final all = <EquipmentText>[
      for (final l in startingLines(view) ?? const <EquipmentLine>[])
        (text: l.count > 1 ? l10n.compPackItem(l.count, name(l)) : name(l), id: view.catalog.byId.containsKey(l.id) ? l.id : null),
    ];
    final gold = startingGold(view);
    final first = all.take(_gearShown).toList(), rest = all.skip(_gearShown).toList();
    return _Titled(icon: AtlasIcons.setInventory, title: l10n.creationGearTitle, children: [
      CreationEquipmentList(names: names, gp: rest.isEmpty ? gold : 0, lines: first),
      if (rest.isNotEmpty)
        AtlasFoldRow(
          key: const Key('ready-gear-more'),
          title: l10n.creationGearMore(rest.length + (gold > 0 ? 1 : 0)),
          preview: [for (final l in rest) l.text, if (gold > 0) l10n.creationEquipmentGp(gold)].join(', '),
          child: CreationEquipmentList(names: names, gp: gold, lines: rest),
        ),
    ]);
  }
}
