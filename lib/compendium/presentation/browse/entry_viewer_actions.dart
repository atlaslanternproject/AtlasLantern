// COMPENDIO — pulsanti sotto la carta aperta (Q11-3; oggetti F4 09/12/2026).
// - Oggetti: "Usa" (solo se l'oggetto ha un uso: Accendi per le luci → pop-up REG037;
//   Usa / Usa una carica → arriva con l'inventario), "Aggiungi all'inventario" (da F5.5:
//   pop-up add_to_inventory_popup.dart, personaggio + contenitore + quantità) e Preferito.
// - Altre voci: "Aggiungi al personaggio" (in arrivo) e Preferito.
// Aree da 48 px; colori dal tema.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/widgets/feedback/coming_soon.dart';
import '../../domain/compendium_entry.dart';
import '../../providers/compendium_choices_providers.dart';
import '../../../features/characters/presentation/inventory/add_to_inventory_popup.dart';
import '../../../features/characters/providers/character_providers.dart';
import 'light_timer_popup.dart';

class EntryViewerActions extends ConsumerWidget {
  const EntryViewerActions({super.key, required this.entry});

  final CompendiumEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final lang = Localizations.localeOf(context).languageCode;
    final favorite = ref.watch(compendiumChoicesProvider.select((c) => c.favorites.contains(entry.id)));
    final item = entry.type == 'item';
    // Tiene pronto l'elenco dei personaggi per "Aggiungi all'inventario" (F5.5).
    if (item) ref.watch(characterListProvider);
    final use = item ? entry.data['use'] as String? : null;
    final tall = const Size.fromHeight(AtlasLayout.minTouchTarget);
    final outlined = OutlinedButton.styleFrom(
      minimumSize: tall,
      foregroundColor: p.textPrimary,
      side: BorderSide(color: p.border),
    );
    void useIt() {
      final minutes = ((entry.data['light'] as Map?)?['minutes'] as num?)?.toInt();
      if (use == 'light' && minutes != null) {
        showLightTimer(context, entry.displayName(lang), minutes);
      } else {
        showComingSoon(context, message: l10n.compItemUseSoon);
      }
    }

    return Column(
      children: [
        if (use != null) ...[
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('viewer-use'),
              onPressed: useIt,
              icon: Icon(use == 'light' ? Icons.local_fire_department_outlined : Icons.back_hand_outlined),
              label: Text(switch (use) {
                'light' => l10n.compItemUseLight,
                'charge' => l10n.compItemUseCharge,
                _ => l10n.compItemUseConsume,
              }),
              style: outlined,
            ),
          ),
          const SizedBox(height: AtlasSpacing.sm),
        ],
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                key: const Key('viewer-add'),
                onPressed: () => item
                    ? showAddToInventory(context, ref, entry)
                    : showComingSoon(context, message: l10n.compAddToCharacterSoon),
                icon: Icon(item ? Icons.backpack_outlined : Icons.person_add_alt),
                label: Text(item ? l10n.compItemAddInventory : l10n.compAddToCharacter),
                style: FilledButton.styleFrom(
                  minimumSize: tall,
                  backgroundColor: p.primary,
                  foregroundColor: p.onPrimary,
                ),
              ),
            ),
            const SizedBox(width: AtlasSpacing.sm),
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('viewer-favorite'),
                onPressed: () => ref.read(compendiumChoicesProvider.notifier).toggleFavorite(entry.id),
                icon: Icon(favorite ? Icons.star : Icons.star_border, color: p.gold),
                label: Text(favorite ? l10n.compFavoriteOn : l10n.compFavorite),
                style: outlined.copyWith(side: WidgetStatePropertyAll(BorderSide(color: p.gold))),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
