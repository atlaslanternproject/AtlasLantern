// PERSONAGGI — "Indossa" e "Impugna" nel pop-up di un oggetto (31/12/2026, disegno "inventario"): solo
// per armature, scudi e armi. Dice quanto tempo serve (REG050) e avvisa se manca l'addestramento
// (REG049), senza bloccare. Regole in domain/worn_items.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../rules/rules.dart';
import '../../domain/character.dart';
import '../../domain/sheet/sheet_build.dart';
import '../../domain/worn_items.dart';
import '../../providers/character_providers.dart';
import '../../providers/sheet_providers.dart';
import '../sheet/sheet_edit.dart';

class ItemWearAction extends ConsumerWidget {
  const ItemWearAction({super.key, required this.character, required this.itemId});

  final Character character;
  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lookup = ref.watch(catalogLookupProvider);
    final item = character.play.items[itemId]!;
    final kind = wearKind(item, lookup);
    if (kind == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final p = context.atlas;
    final on = isWorn(item);
    final category = '${lookup(item.ref)!.data['armorCategory']}';
    final time = kind == WearKind.weapon ? null : armorDonDoffMinutes(ArmorCategory.values.byName(category));
    final classes = sheetClasses(character.base, ref.watch(sheetCatalogProvider));
    final trained = {if (classes.isNotEmpty) ...classes.first.data.armor, for (final c in classes) for (final g in c.grants) ...g.armor};
    final untrained = kind != WearKind.weapon && classes.isNotEmpty && !trained.contains(kind == WearKind.shield ? 'shields' : category);
    Widget note(String text, Color color) => Text(text, textAlign: TextAlign.center, style: AtlasText.subtitle.copyWith(color: color));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: AtlasSpacing.sm),
      OutlinedButton.icon(
        key: const Key('item-wear'),
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget)),
        onPressed: () => applyCharacterChange(ref, character, (c) => wearItem(c, itemId, on: !on, lookup: lookup)),
        icon: Icon(on ? Icons.remove_circle_outline : Icons.check_circle_outline),
        label: Text(on ? l10n.itemUnwear(kind.name) : l10n.itemWear(kind.name)),
      ),
      if (time != null) note(l10n.itemWearTime(on ? time.doff : time.don), p.textSecondary),
      if (untrained) note(l10n.itemUntrained(kind.name), p.warning),
    ]);
  }
}
