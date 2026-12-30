// COMPENDIO — "Tira sulla tabella" (29/12/2026): sotto il testo di una voce con data.roll
// (oggi i Monili, EQT007, d100) un pulsante tira il dado e mostra la riga del risultato in un
// pop-up. Il tiro passa da rollDice, quindi segue Torre > Gameplay come ogni "Tira" (Manuale =
// si scrive il dado vero). La riga si legge dal testo nella lingua scelta (domain/roll_table.dart).
// Colori, spazi e caratteri dai token del tema.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/dice/dice_type.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/widgets/cards/atlas_card.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../features/settings/presentation/widgets/gameplay/dice_roll_action.dart';
import '../../domain/compendium_entry.dart';
import '../../domain/roll_table.dart';

class RollTableSection extends ConsumerWidget {
  const RollTableSection({super.key, required this.entry});

  final CompendiumEntry entry;

  Future<void> _roll(BuildContext context, WidgetRef ref, int faces) async {
    final l10n = context.l10n;
    final dice = DiceType.values.firstWhere((t) => t.sides == faces, orElse: () => DiceType.d100);
    final r = await rollDice(context, ref, dice);
    if (r == null || !context.mounted) return;
    final lang = Localizations.localeOf(context).languageCode;
    final n = r.result.total;
    final row = rollTableRow(entry.textIn(lang) ?? entry.textIn('en') ?? '', n);
    // Se manca la riga (non dovrebbe: il controllo dei pacchetti lo vieta) lo si dice, senza inventare.
    await showAtlasMessage(context, row == null ? l10n.compRollTableMissing(n) : row.join(' — '),
        title: l10n.compRollTableResult(n));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final faces = rollTableFaces(entry);
    if (faces == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AtlasSpacing.md),
      child: AtlasCard(
        child: Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget, minWidth: AtlasLayout.minTouchTarget),
            child: FilledButton.icon(
              key: const Key('roll-table'),
              onPressed: () => _roll(context, ref, faces),
              icon: const Icon(Icons.casino_outlined),
              label: Text(context.l10n.compRollTable('d$faces')),
            ),
          ),
        ),
      ),
    );
  }
}
