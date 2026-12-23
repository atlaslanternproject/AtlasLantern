// PERSONAGGI — pop-up "Aggiungi all'inventario" dalla Biblioteca (F5.5, 22/12/2026).
// Si sceglie il personaggio (già scelto l'ultimo aperto, o l'unico), dove metterlo
// (Addosso o uno dei suoi contenitori) e quanti pezzi (di partenza una confezione del
// manuale: 20 frecce). "Aggiungi" lo mette nell'inventario (sommando a una riga uguale) e
// dice cosa è stato fatto. Senza personaggi spiega di crearne uno nella Taverna.
// Dotazione (24/12/2026): arriva il suo contenitore con dentro il contenuto (pack_actions.dart);
// quello che non ci sta resta addosso e il messaggio finale lo dice (23/12/2026).
// Contenitore troppo pieno o carico superato: solo avvisi nella scheda, mai blocchi.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../compendium/domain/compendium_entry.dart';
import '../../../../compendium/domain/item_price.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../core/widgets/inputs/atlas_number_popup.dart';
import '../../../../core/widgets/inputs/atlas_number_stepper.dart';
import '../../domain/character.dart';
import '../../domain/character_limits.dart';
import '../../domain/character_listing.dart';
import '../../domain/inventory_actions.dart';
import '../../domain/inventory_tree.dart';
import '../../domain/item_stats.dart';
import '../../domain/pack_actions.dart';
import '../../providers/character_providers.dart';
import '../../providers/last_character_provider.dart';
import '../sheet/sheet_edit.dart';
import 'item_label.dart';

Future<void> showAddToInventory(BuildContext context, WidgetRef ref, CompendiumEntry entry) async {
  final l10n = context.l10n;
  // Aspetta l'elenco se nessuna pagina l'ha ancora letto (es. Taverna mai aperta).
  CharacterListing? listing;
  try {
    listing = ref.read(characterListProvider).value ??
        await ref.read(characterListProvider.future).timeout(const Duration(seconds: 5));
  } catch (_) {
    listing = null;
  }
  if (!context.mounted) return;
  final editable = [
    for (final c in listing?.characters ?? const <Character>[])
      if (listing!.canEdit(c.id)) c,
  ];
  if (editable.isEmpty) {
    await showAtlasMessage(context, l10n.inventoryNoCharacters);
    return;
  }
  final done = await showAtlasPopup<String>(context, (_) => _AddPopup(entry: entry, characters: editable));
  if (done != null && context.mounted) await showAtlasMessage(context, done);
}

class _AddPopup extends ConsumerStatefulWidget {
  const _AddPopup({required this.entry, required this.characters});

  final CompendiumEntry entry;
  final List<Character> characters;

  @override
  ConsumerState<_AddPopup> createState() => _AddPopupState();
}

class _AddPopupState extends ConsumerState<_AddPopup> {
  late String _characterId = _initialCharacter();
  String? _containerId;
  late int _quantity = (widget.entry.data['quantity'] as num?)?.toInt().clamp(1, maxItemQuantity) ?? 1;
  bool _full = false;

  String _initialCharacter() {
    final last = ref.read(lastCharacterProvider);
    return widget.characters.any((c) => c.id == last) ? last! : widget.characters.first.id;
  }

  Character get _character => widget.characters.firstWhere((c) => c.id == _characterId);

  void _add() {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final c = ref.read(characterListProvider).value?.byId(_characterId) ?? _character;
    final lookup = ref.read(catalogLookupProvider);
    final after = applyCharacterChange(
        ref,
        c,
        (c) => isPack(widget.entry)
            ? addPackFromCatalog(c, widget.entry, lookup, quantity: _quantity, containerId: _containerId)
            : addFromCatalog(c, widget.entry, quantity: _quantity, containerId: _containerId));
    if (after == null) {
      setState(() => _full = true);
      return;
    }
    ref.read(lastCharacterProvider.notifier).opened(c.id);
    final added = l10n.inventoryAdded(_quantity, widget.entry.displayName(lang), c.base.name);
    Navigator.pop(context, isPack(widget.entry) ? '$added${_outsideNote(lookup, lang)}' : added);
  }

  // Dotazione troppo pesante per il suo contenitore: dice cosa è rimasto addosso (pack_actions.dart).
  String _outsideNote(CatalogLookup lookup, String lang) {
    final split = splitPack(widget.entry, lookup);
    if (split.outside.isEmpty) return '';
    String name(String id) => lookup(id)?.displayName(lang) ?? id;
    final items = [for (final (id, n) in split.outside) n == 1 ? name(id) : context.l10n.compPackItem(n, name(id))];
    return ' ${context.l10n.inventoryPackOutside(name(split.box), items.join(', '))}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final lang = Localizations.localeOf(context).languageCode;
    final lookup = ref.watch(catalogLookupProvider);
    final label = AtlasText.optionTitle.copyWith(color: p.textPrimary);
    final c = _character;
    final containers = moveTargets(c, null, lookup);
    final packBox = isPack(widget.entry) ? packContents(widget.entry).firstOrNull : null;
    if (_containerId != null && !containers.contains(_containerId)) _containerId = null;
    ChoiceChip chip(Key key, String text, bool selected, VoidCallback onTap) => ChoiceChip(
          key: key,
          materialTapTargetSize: MaterialTapTargetSize.padded,
          label: Text(text),
          selected: selected,
          onSelected: (_) => onTap(),
        );
    return AtlasPopup(
      title: l10n.inventoryAddTitle,
      message: widget.entry.displayName(lang),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (packBox != null)
            Padding(
              padding: const EdgeInsets.only(top: AtlasSpacing.sm),
              child: Text(l10n.inventoryPackNote(lookup(packBox.$1)?.displayName(lang) ?? packBox.$1),
                  style: AtlasText.subtitle.copyWith(color: p.textMuted)),
            ),
          const SizedBox(height: AtlasSpacing.md),
          Text(l10n.inventoryAddCharacter, style: label),
          Wrap(spacing: AtlasSpacing.sm, children: [
            for (final ch in widget.characters)
              chip(Key('add-character-${ch.id}'), ch.base.name, ch.id == _characterId,
                  () => setState(() {
                    _characterId = ch.id;
                    _containerId = null;
                    _full = false;
                  })),
          ]),
          const SizedBox(height: AtlasSpacing.sm),
          Text(l10n.inventoryAddWhere, style: label),
          Wrap(spacing: AtlasSpacing.sm, children: [
            chip(const Key('add-where-person'), l10n.inventoryOnPerson, _containerId == null,
                () => setState(() => _containerId = null)),
            for (final id in containers)
              chip(Key('add-where-$id'), itemLabel(l10n, c.play.items[id]!, lookup, lang), _containerId == id,
                  () => setState(() => _containerId = id)),
          ]),
          const SizedBox(height: AtlasSpacing.sm),
          Text(l10n.inventoryAddQuantity, style: label),
          Center(
            child: AtlasNumberStepper(
              key: const Key('add-quantity'),
              value: _quantity,
              min: 1,
              max: maxItemQuantity,
              decreaseLabel: l10n.inventoryLess,
              increaseLabel: l10n.inventoryMore,
              valueLabel: '${l10n.inventoryAddQuantity} $_quantity',
              onChanged: (v) => setState(() => _quantity = v),
              onTapValue: () async {
                final n = await showAtlasNumberInput(context,
                    title: l10n.inventoryHowMany, initial: _quantity, min: 1, max: maxItemQuantity);
                if (n != null && mounted) setState(() => _quantity = n);
              },
            ),
          ),
          if (_full)
            Text(l10n.inventoryFull(c.base.name), style: AtlasText.subtitle.copyWith(color: p.error)),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.commonCancel)),
        AtlasPopupButton(key: const Key('add-confirm'), text: l10n.inventoryAddConfirm, onPressed: _add),
      ],
    );
  }
}
