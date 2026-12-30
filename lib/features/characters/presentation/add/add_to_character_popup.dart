// PERSONAGGI — pop-up "Aggiungi al personaggio" dalla Biblioteca (31/12/2026), sorella di
// add_to_inventory_popup.dart: personaggio (già scelto l'ultimo aperto), dove metterlo e gli
// avvisi. Calcoli in domain/library_add.dart. Fuori lista, oltre il numero o di livello troppo
// alto si può aggiungere lo stesso; se c'è già lo dice e "Aggiungi" è spento.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../compendium/domain/compendium_entry.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../domain/character.dart';
import '../../domain/library_add.dart';
import '../../providers/character_actions.dart';
import '../../providers/character_providers.dart';
import '../../providers/last_character_provider.dart';
import '../../providers/sheet_providers.dart';
import '../sheet/sheet_edit.dart';
import 'editable_characters.dart';
import 'undo_popup.dart';

typedef _Added = ({Character before, Character after, AddPlace place});

Future<void> showAddToCharacter(BuildContext context, WidgetRef ref, CompendiumEntry entry) async {
  final l10n = context.l10n;
  final actions = ref.read(characterActionsProvider);
  final lang = Localizations.localeOf(context).languageCode;
  final characters = await editableCharacters(ref);
  if (!context.mounted) return;
  if (characters.isEmpty) return showAtlasMessage(context, l10n.libraryAddNoCharacters);
  final done = await showAtlasPopup<_Added>(context, (_) => _AddPopup(entry: entry, characters: characters));
  if (done == null || !context.mounted) return;
  await showDoneWithUndo(context, actions,
      message: l10n.libraryAdded(entry.displayName(lang), done.after.base.name, done.place.name), before: done.before, after: done.after);
}

class _AddPopup extends ConsumerStatefulWidget {
  const _AddPopup({required this.entry, required this.characters});

  final CompendiumEntry entry;
  final List<Character> characters;

  @override
  ConsumerState<_AddPopup> createState() => _AddPopupState();
}

class _AddPopupState extends ConsumerState<_AddPopup> {
  late String _id = proposedCharacter(ref, widget.characters);
  AddPlace? _place;
  bool _full = false;

  void _add(Character c, AddPlace place) {
    final after = applyCharacterChange(ref, c, (c) => addFromLibrary(c, widget.entry, place));
    if (after == null) return setState(() => _full = true);
    ref.read(lastCharacterProvider.notifier).opened(c.id);
    Navigator.pop<_Added>(context, (before: c, after: after, place: place));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final lang = Localizations.localeOf(context).languageCode;
    final catalog = ref.watch(sheetCatalogProvider);
    final c = ref.watch(characterListProvider).value?.byId(_id) ?? widget.characters.firstWhere((c) => c.id == _id);
    final places = addPlaces(c.base, widget.entry, catalog);
    // Proposta: il primo posto dove non c'è ancora (es. già nel libro → da preparare).
    final free = places.where((x) => !alreadyThere(c.base, widget.entry, x, catalog));
    final place = places.contains(_place) ? _place! : free.firstOrNull ?? places.first;
    final there = alreadyThere(c.base, widget.entry, place, catalog);
    final cls = catalog.byId[c.base.build.classes.firstOrNull?.id]?.displayName(lang) ?? '';
    final notes = there
        ? [l10n.libraryAlready(c.base.name, place.name)]
        : [for (final w in addWarnings(c.base, widget.entry, place, catalog)) l10n.libraryWarning(w.code, cls, w.n, w.max)];
    final label = AtlasText.optionTitle.copyWith(color: p.textPrimary);
    ChoiceChip chip(String key, String text, bool selected, VoidCallback onTap) => ChoiceChip(
          key: Key(key),
          materialTapTargetSize: MaterialTapTargetSize.padded,
          label: Text(text),
          selected: selected,
          onSelected: (_) => setState(() {
            _full = false;
            onTap();
          }),
        );
    return AtlasPopup(
      title: l10n.compAddToCharacter,
      message: widget.entry.displayName(lang),
      content: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: AtlasSpacing.md),
        Text(l10n.inventoryAddCharacter, style: label),
        Wrap(spacing: AtlasSpacing.sm, children: [
          for (final ch in widget.characters)
            chip('add-character-${ch.id}', ch.base.name, ch.id == _id, () {
              _id = ch.id;
              _place = null;
            }),
        ]),
        if (places.length > 1) ...[
          const SizedBox(height: AtlasSpacing.sm),
          Text(l10n.inventoryAddWhere, style: label),
          Wrap(spacing: AtlasSpacing.sm, children: [
            for (final x in places) chip('add-place-${x.name}', l10n.libraryPlace(x.name), x == place, () => _place = x),
          ]),
        ],
        for (final (i, n) in notes.indexed) ...[
          const SizedBox(height: AtlasSpacing.sm),
          AtlasErrorBox(key: Key(there ? 'add-already' : 'add-warning-$i'), message: n, info: true),
        ],
        if (!there && notes.isNotEmpty) ...[
          const SizedBox(height: AtlasSpacing.sm),
          Text(l10n.libraryWarnFree, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
        ],
        if (_full) ...[const SizedBox(height: AtlasSpacing.sm), AtlasErrorBox(key: const Key('add-full'), message: l10n.libraryFull(c.base.name))],
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.commonCancel)),
        AtlasPopupButton(
            key: const Key('add-confirm'), text: notes.isEmpty || there ? l10n.inventoryAddConfirm : l10n.libraryAddAnyway, onPressed: there ? null : () => _add(c, place)),
      ],
    );
  }
}
