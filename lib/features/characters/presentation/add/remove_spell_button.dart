// SCHEDA, MAGIA — "Togli dai preparati / dai trucchetti / dal libro" sotto la carta aperta dalla
// scheda (31/12/2026), con "Annulla". Non compare per ciò che danno classe, sottoclasse, specie o
// talenti (sempre preparati) né se il personaggio si può solo guardare.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../compendium/domain/compendium_entry.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../domain/library_add.dart';
import '../../providers/character_actions.dart';
import '../../providers/character_providers.dart';
import '../sheet/sheet_edit.dart';
import 'undo_popup.dart';

class RemoveSpellButton extends ConsumerWidget {
  const RemoveSpellButton({super.key, required this.characterId, required this.entry});

  final String characterId;
  final CompendiumEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final listing = ref.watch(characterListProvider).value;
    final c = listing?.byId(characterId);
    final place = c == null || !listing!.canEdit(characterId) ? null : removablePlace(c.base, entry.id);
    if (c == null || place == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AtlasSpacing.sm),
      child: OutlinedButton.icon(
        key: const Key('viewer-remove'),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget),
          foregroundColor: p.textPrimary,
          side: BorderSide(color: p.border),
        ),
        icon: const Icon(Icons.remove_circle_outline),
        label: Text(l10n.libraryRemoveFrom(place.name)),
        onPressed: () {
          final navigator = Navigator.of(context), actions = ref.read(characterActionsProvider);
          final name = entry.displayName(Localizations.localeOf(context).languageCode);
          final after = applyCharacterChange(ref, c, (c) => removeSpell(c, entry.id));
          if (after == null) return;
          navigator.pop(); // si chiude la carta e resta la scheda
          showDoneWithUndo(navigator.context, actions, message: l10n.libraryRemoved(name, c.base.name), before: c, after: after);
        },
      ),
    );
  }
}
