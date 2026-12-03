// Scheda "Storico dei tiri" di Gameplay (03/12/2026): gli ultimi tiri salvati sul
// dispositivo (roll_history_provider.dart), il più recente in cima, con dettaglio
// ("d20: 14 + 5 = 19"), ora, simbolo del dado fisico e di critico/fallimento.
// "Cancella storico" chiede conferma e svuota l'elenco.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/dice/dice_roll_format.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../../domain/roll_history_entry.dart';
import '../../../provider/regional_provider.dart';
import '../../../provider/roll_history_provider.dart';

class RollHistoryCard extends ConsumerStatefulWidget {
  const RollHistoryCard({super.key});

  @override
  ConsumerState<RollHistoryCard> createState() => _RollHistoryCardState();
}

class _RollHistoryCardState extends ConsumerState<RollHistoryCard> {
  bool _open = false;

  Future<void> _clear() async {
    final ok = await showAtlasPopup<bool>(context, (context) {
      final l10n = context.l10n;
      return AtlasPopup(
        icon: Icons.delete_outline,
        title: l10n.rollHistoryClear,
        message: l10n.rollHistoryClearBody,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          AtlasPopupButton(
            text: l10n.rollHistoryClear,
            destructive: true,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      );
    });
    if (ok == true) await ref.read(rollHistoryProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final history = ref.watch(rollHistoryProvider);
    return AtlasSettingsCard(
      icon: Icons.history,
      title: l10n.rollHistory,
      subtitle: l10n.rollHistoryCount(history.length),
      expanded: _open,
      onTap: () => setState(() => _open = !_open),
      children: [
        if (history.isEmpty)
          Text(l10n.rollHistoryEmpty, style: TextStyle(color: context.atlas.textMuted))
        else ...[
          for (final e in history) _HistoryRow(entry: e),
          const SizedBox(height: AtlasSpacing.sm),
          OutlinedButton.icon(
            icon: const Icon(Icons.delete_outline),
            label: Text(l10n.rollHistoryClear),
            onPressed: _clear,
          ),
        ],
      ],
    );
  }
}

class _HistoryRow extends ConsumerWidget {
  const _HistoryRow({required this.entry});
  final RollHistoryEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final r = entry.result;
    final formats = ref.watch(atlasFormatsProvider);
    final (IconData? icon, String? tag) = r.isCritical
        ? (Icons.auto_awesome, l10n.rollCritical)
        : r.isCriticalFailure
            ? (Icons.heart_broken_outlined, l10n.rollFumble)
            : (null, null);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AtlasSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${r.diceType.name}: ${r.detail}${tag != null ? ' · $tag' : ''}',
              style: TextStyle(color: context.atlas.textPrimary),
            ),
          ),
          if (icon != null) Icon(icon, size: 18, color: context.atlas.textSecondary),
          if (entry.physical)
            Icon(Icons.front_hand_outlined,
                size: 18, color: context.atlas.textSecondary, semanticLabel: l10n.rollPhysical),
          const SizedBox(width: AtlasSpacing.sm),
          Text(formats.dateTime(entry.at), style: TextStyle(color: context.atlas.textMuted)),
        ],
      ),
    );
  }
}
