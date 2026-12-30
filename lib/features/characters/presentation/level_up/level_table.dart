// SALI DI LIVELLO — la tabella Cosa cambia / Prima / Dopo (31/12/2026: tolta dalla conferma per usarla
// anche in "Annulla l'ultima salita"). Le righe: domain/level_up/level_up_compare.dart.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/widgets/tables/atlas_table.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../creation/presentation/creation_ability_card.dart' show signedNumber;
import '../../domain/level_up/level_up_compare.dart';

String _cell(AppLocalizations l10n, String row, Object value) => switch (value) {
      final List<int> slots => switch ([for (final (i, n) in slots.indexed) if (n > 0) l10n.levelSlotsOf(n, i + 1)]) { [] => '0', final l => l.join(', ') },
      final int n when row == 'proficiency' || row == 'initiative' => signedNumber(n),
      _ => '$value',
    };

class LevelTable extends StatelessWidget {
  const LevelTable({super.key, required this.rows, this.before});

  final List<LevelRow> rows;

  /// Titolo della colonna di mezzo (null = "Prima").
  final String? before;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String label(String row) => row.startsWith('AST') ? l10n.ruleAbilityName(row) : l10n.levelRow(row);
    return AtlasTable(
      key: const Key('level-table'),
      header: [l10n.levelTableWhat, before ?? l10n.levelTableBefore, l10n.levelTableAfter],
      rows: [
        for (final r in rows) [label(r.row), _cell(l10n, r.row, r.before), _cell(l10n, r.row, r.after)],
      ],
    );
  }
}
