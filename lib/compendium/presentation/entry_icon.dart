// Icona di una voce del compendio (08/12/2026): UNICO posto che sceglie l'icona.
// Il nome del file è l'ID della voce: incantesimi → SpellIcon (assets/icons/spells),
// tipi di danno → DamageSymbol (simbolo colorato, F1 09/12/2026), regole REG → libro,
// dati di tiro SAZ → icona dell'incantesimo collegato,
// lingue LNG001–019 → un'icona sola LNG000 (approvata il 23/12/2026; è solo un'immagine,
// non una voce), sottoclassi SCL → icona della classe, tutto il resto (condizioni CND, oggetti, armi...) → ItemIcon (assets/models/items).
// Scura o chiara secondo il tema (ThemedPictureIcon). Nessun elenco scritto a mano.
import 'package:flutter/material.dart';
import '../../core/widgets/icons/damage_symbol.dart';
import '../../core/widgets/icons/item_icon.dart';
import '../../core/widgets/icons/spell_icon.dart';
import '../domain/compendium_entry.dart';

/// Icona unica di tutte le lingue (assets/models/items/LNG000.png e la versione chiara).
const String languageIconId = 'LNG000';

class EntryIcon extends StatelessWidget {
  const EntryIcon({super.key, required this.entry, this.size = 48, this.semanticLabel});

  final CompendiumEntry entry;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => switch (entry.type) {
        'spell' => SpellIcon(spellId: entry.id, size: size, semanticLabel: semanticLabel),
        // Dati di tiro (24/12/2026): l'icona del loro incantesimo, niente file nuovi.
        'spell_action' => SpellIcon(spellId: '${entry.data['spell']}', size: size, semanticLabel: semanticLabel),
        // Regole del motore (F2): un'icona sola, niente file per ognuna.
        'rule' => Icon(Icons.menu_book, size: size * 0.8, semanticLabel: semanticLabel),
        'damage_type' => DamageSymbol(code: '${entry.data['code']}', size: size, semanticLabel: semanticLabel),
        'language' => ItemIcon(itemId: languageIconId, size: size, semanticLabel: semanticLabel),
        // Sottoclassi (24/12/2026): l'icona della loro classe (CLS…), finché non ne hanno una propria.
        'subclass' => ItemIcon(itemId: '${entry.data['class']}', size: size, semanticLabel: semanticLabel),
        _ => ItemIcon(itemId: entry.id, size: size, semanticLabel: semanticLabel),
      };
}
