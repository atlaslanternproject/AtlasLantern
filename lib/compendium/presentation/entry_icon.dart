// Icona di una voce del compendio (08/12/2026): UNICO posto che sceglie l'icona.
// Il nome del file è l'ID della voce: incantesimi → SpellIcon (assets/icons/spells),
// tipi di danno → DamageSymbol (simbolo colorato, F1 09/12/2026), regole REG → icona del loro
// argomento (data.icon, RGT…; mappa_icone.json di Yato, 29/12/2026; senza: CAT002 Regole),
// dati di tiro SAZ → icona dell'incantesimo collegato,
// lingue LNG001–019 → un'icona sola LNG000 (approvata il 23/12/2026; è solo un'immagine,
// non una voce), sottoclassi SCL → la LORO icona (SCL001… dal 26/12/2026), tutto il resto (condizioni CND, oggetti, armi...) → ItemIcon (assets/models/items).
// Scura o chiara secondo il tema; senza icona propria → icona di riserva (tutto in
// ThemedPictureIcon). Nessun elenco scritto a mano.
// 29/12/2026: una voce con data.icon (gruppo dell'equipaggiamento) usa quella icona.
import 'package:flutter/material.dart';
import '../../core/widgets/icons/damage_symbol.dart';
import '../../core/widgets/icons/item_icon.dart';
import '../../core/widgets/icons/spell_icon.dart';
import '../domain/compendium_entry.dart';
import '../domain/entry_icon_ref.dart';

export '../domain/entry_icon_ref.dart' show languageIconId, ruleFallbackIcon;

class EntryIcon extends StatelessWidget {
  const EntryIcon({super.key, required this.entry, this.size = 48, this.semanticLabel});

  final CompendiumEntry entry;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    // Quale icona: compendium/domain/entry_icon_ref.dart (29/12/2026, stessa scelta di prima).
    final ref = entryIconRef(entry);
    return switch (ref.kind) {
      EntryIconKind.spell => SpellIcon(spellId: ref.id, size: size, semanticLabel: semanticLabel),
      EntryIconKind.damage => DamageSymbol(code: ref.id, size: size, semanticLabel: semanticLabel),
      EntryIconKind.item => ItemIcon(itemId: ref.id, size: size, semanticLabel: semanticLabel),
    };
  }
}
