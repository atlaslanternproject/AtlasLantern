// Impostazioni → Gameplay → prova di un tiro → opzioni del Motore (SOLO modalità
// sviluppatore, 08/12/2026): condizioni di chi tira, prese dal compendio. Il tiro
// è una prova di caratteristica: le condizioni aggiungono vantaggio o svantaggio
// (es. Avvelenato → svantaggio; con Vantaggio scelto si annullano).
// Nomi dal compendio nella lingua scelta; chip da 48 px; colori dal tema.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../compendium/presentation/entry_icon.dart';
import '../../../../../compendium/providers/compendium_providers.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../rules/conditions.dart';

class RollConditionsDev extends ConsumerWidget {
  const RollConditionsDev({super.key, required this.selected, required this.onChanged});

  final Set<Condition> selected;
  final ValueChanged<Set<Condition>> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(compendiumProvider).value;
    if (data == null) return const SizedBox.shrink();
    final lang = Localizations.localeOf(context).languageCode;
    final entries = data.byId.values.where((e) => e.type == 'condition').toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(context.l10n.rollDevConditions, style: TextStyle(color: context.atlas.textSecondary)),
      const SizedBox(height: AtlasSpacing.xs),
      Wrap(spacing: AtlasSpacing.xs, runSpacing: AtlasSpacing.xs, children: [
        for (final e in entries)
          if (Condition.values.where((c) => c.name == e.data['code']).firstOrNull case final c?)
            FilterChip(
              materialTapTargetSize: MaterialTapTargetSize.padded, // area da 48 px
              avatar: EntryIcon(entry: e, size: 24),
              label: Text(e.displayName(lang)),
              selected: selected.contains(c),
              onSelected: (on) => onChanged(on ? {...selected, c} : ({...selected}..remove(c))),
            ),
      ]),
    ]);
  }
}
