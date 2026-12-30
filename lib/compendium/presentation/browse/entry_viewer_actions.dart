// COMPENDIO — pulsanti sotto la carta aperta (Q11-3; oggetti F4 09/12/2026).
// - Oggetti: "Usa" (solo se l'oggetto ha un uso: Accendi per le luci → pop-up REG037;
//   Usa / Usa una carica → arriva con l'inventario), "Aggiungi all'inventario" (da F5.5:
//   pop-up add_to_inventory_popup.dart, personaggio + contenitore + quantità) e Preferito.
// - Incantesimi e talenti senza scelte: "Aggiungi al personaggio" (31/12/2026,
//   add_to_character_popup.dart); le altre voci hanno solo Preferito.
// - Ospite (22/12/2026): "Aggiungi…" e Preferito chiedono l'accesso (sign_in_prompt.dart);
//   sotto, la fonte della voce (SRD 5.2.1, CC-BY-4.0). "Usa" delle luci resta: non salva.
// - Tutte (29/12/2026, Parte 8): "Confronta" con un'altra voce dello stesso tipo
//   (compare/compare_picker.dart), anche per gli ospiti: non salva niente.
// Aree da 48 px; colori dal tema.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/feedback/coming_soon.dart';
import '../../../core/widgets/icons/atlas_icon.dart';
import '../../domain/compendium_entry.dart';
import '../../domain/item_price.dart';
import '../../providers/compendium_choices_providers.dart';
import '../../../features/characters/domain/library_add.dart';
import '../../../features/characters/presentation/add/add_to_character_popup.dart';
import '../../../features/characters/presentation/inventory/add_to_inventory_popup.dart';
import '../../../features/auth/presentation/widgets/sign_in_prompt.dart';
import '../../../features/auth/providers/guest_provider.dart';
import '../../../features/characters/providers/character_providers.dart';
import '../compare/compare_picker.dart';
import 'light_timer_popup.dart';

class EntryViewerActions extends ConsumerWidget {
  const EntryViewerActions({super.key, required this.entry});

  final CompendiumEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final lang = Localizations.localeOf(context).languageCode;
    final favorite = ref.watch(shownFavoritesProvider).contains(entry.id);
    final item = isInventoryItem(entry);
    final addable = item || canAddToCharacter(entry);
    final guest = ref.watch(isGuestProvider);
    // Tiene pronto l'elenco dei personaggi per "Aggiungi…" (F5.5).
    if (addable && !guest) ref.watch(characterListProvider);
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
            if (addable) ...[
              Expanded(
                child: FilledButton.icon(
                  key: const Key('viewer-add'),
                  onPressed: () => guest
                      ? showSignInPrompt(context, item ? l10n.signInReasonInventory : l10n.signInReasonCharacter)
                      : item
                      ? showAddToInventory(context, ref, entry)
                      : showAddToCharacter(context, ref, entry),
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
            ],
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('viewer-favorite'),
                onPressed: () => guest
                    ? showSignInPrompt(context, l10n.signInReasonFavorite)
                    : ref.read(compendiumChoicesProvider.notifier).toggleFavorite(entry.id),
                icon: Icon(favorite ? Icons.star : Icons.star_border, color: p.gold),
                label: Text(favorite ? l10n.compFavoriteOn : l10n.compFavorite),
                style: outlined.copyWith(side: WidgetStatePropertyAll(BorderSide(color: p.gold))),
              ),
            ),
          ],
        ),
        const SizedBox(height: AtlasSpacing.sm),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            key: const Key('viewer-compare'),
            onPressed: () => showComparePicker(context, entry),
            icon: AtlasIcon(AtlasIcons.setCompare, color: p.primary, size: 24),
            label: Text(l10n.compCompare),
            style: outlined,
          ),
        ),
        if (guest) ...[
          const SizedBox(height: AtlasSpacing.sm),
          Text(
            l10n.guestEntrySource,
            key: const Key('viewer-source'),
            textAlign: TextAlign.center,
            style: AtlasText.subtitle.copyWith(color: p.textMuted),
          ),
        ],
      ],
    );
  }
}
