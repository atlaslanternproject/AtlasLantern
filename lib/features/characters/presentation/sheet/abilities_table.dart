// PERSONAGGI — le 6 caratteristiche sulla scheda (26/12/2026, schema 2): nome (sigla),
// punteggio e modificatore (REG002), con la tabella comune dell'app (AtlasTable: su un
// telefono stretto le righe diventano riquadri da sole). Punteggi di PARTENZA come salvati;
// i bonus di background e talenti si sommeranno quando arriva la creazione guidata.
// Testi nei file di traduzione; il segno "+"/"−" da signed() delle regole.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/widgets/tables/atlas_table.dart';
import '../../../../rules/rules.dart';

class AbilitiesTable extends StatelessWidget {
  const AbilitiesTable({super.key, required this.scores});

  /// I 6 punteggi (CharacterBase.abilities).
  final Map<Ast, int> scores;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AtlasTable(
      key: const Key('character-abilities'),
      header: [l10n.characterAbilityCol, l10n.characterScoreCol, l10n.characterModCol],
      rows: [
        for (final a in Ast.values)
          [
            l10n.characterAbilityRow(l10n.ruleAbilityName(a.code), l10n.ruleAbilityAbbr(a.code)),
            '${scores[a]}',
            signed(abilityModifier(scores[a]!)),
          ],
      ],
    );
  }
}
