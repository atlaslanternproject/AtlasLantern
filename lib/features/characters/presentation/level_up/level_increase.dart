// SALI DI LIVELLO — l'aumento dei punteggi di un talento (30/12/2026): "+2 a una" o "+1 a due"
// (Aumento dei punteggi di caratteristica), oppure solo +1 fra le caratteristiche del talento.
// Sotto ogni nome: da quanto a quanto. Oltre il massimo del talento (20, o 30 per i doni epici)
// non si può scegliere. Regola: AbilityIncrease (REG052). La scelta è la lista dei codici, con lo
// stesso codice due volte per il +2.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../rules/rules.dart';
import '../../../creation/domain/creation_choice.dart';
import '../../../creation/presentation/creation_choice_section.dart';
import '../../../creation/presentation/creation_widgets.dart';
import '../../domain/character_scores.dart';
import '../../domain/level_up/level_up_view.dart';

class LevelIncrease extends StatefulWidget {
  const LevelIncrease({super.key, required this.view, required this.choice, required this.onChange});

  final LevelUpView view;
  final CreationChoice choice;
  final DraftChange onChange;

  @override
  State<LevelIncrease> createState() => _LevelIncreaseState();
}

class _LevelIncreaseState extends State<LevelIncrease> {
  List<String> get _picks => widget.view.draft.picks(widget.choice.id);

  /// Il modo scelto fra quelli del talento (indice in AbilityIncrease.options).
  late int _mode = _initial();
  int _initial() {
    final options = widget.view.increase!.options;
    final twice = _picks.toSet().length < _picks.length;
    final i = options.indexWhere((o) => _picks.isEmpty || (o.first > 1) == twice);
    return i < 0 ? 0 : i;
  }

  void _set(List<String> codes) => widget.onChange((d) => d.withPicks(widget.choice.id, codes));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final inc = widget.view.increase!;
    final way = inc.options[_mode.clamp(0, inc.options.length - 1)];
    final by = way.first, now = finalAbilities(widget.view.base);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (inc.options.length > 1) ...[
        CreationChips(
          keyPrefix: 'level-increase',
          options: [for (final (i, o) in inc.options.indexed) CreationOption('$i', o.first > 1 ? l10n.levelIncreaseTwo : l10n.levelIncreaseOneOne)],
          selected: ['$_mode'],
          onChanged: (l) {
            if (l.isEmpty) return;
            setState(() => _mode = int.parse(l.single));
            _set(const []);
          },
        ),
        const SizedBox(height: AtlasSpacing.sm),
      ],
      CreationChips(
        keyPrefix: 'level-ability',
        columns: 2,
        max: way.length,
        options: [
          for (final code in widget.choice.from)
            () {
              final score = now[Ast.byCode(code)!]!;
              final to = score >= inc.max ? score : (score + by).clamp(score, inc.max);
              return CreationOption(code, l10n.ruleAbilityName(code), note: to == score ? l10n.levelScoreMax : l10n.levelScoreFromTo(score, to), enabled: to > score);
            }(),
        ],
        selected: _picks.toSet().toList(),
        onChanged: (l) => _set([for (final code in l) ...List.filled(by, code)]),
      ),
    ]);
  }
}
