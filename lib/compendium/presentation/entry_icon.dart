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
import '../domain/glossary.dart' show glossaryIcon;

/// Icona unica di tutte le lingue (assets/models/items/LNG000.png e la versione chiara).
const String languageIconId = 'LNG000';

/// Icona del riquadro Regole, per una regola senza argomento.
const String ruleFallbackIcon = 'CAT002';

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
        // Regole (29/12/2026): l'icona del loro argomento (RGT001–RGT011), non una per regola.
        'rule' => ItemIcon(itemId: '${entry.data['icon'] ?? ruleFallbackIcon}', size: size, semanticLabel: semanticLabel),
        'damage_type' => DamageSymbol(code: '${entry.data['code']}', size: size, semanticLabel: semanticLabel),
        'language' => ItemIcon(itemId: languageIconId, size: size, semanticLabel: semanticLabel),
        // Glossario (29/12/2026): l'icona della voce richiamata (data.icon), altrimenti CAT004.
        'glossary' => ItemIcon(itemId: '${entry.data['icon'] ?? glossaryIcon}', size: size, semanticLabel: semanticLabel),
        // Piani (29/12/2026, solo pacchetto privato): la loro icona; la voce generale usa CAT005.
        'plane' => ItemIcon(
            itemId: '${entry.data['icon'] ?? (entry.data['group'] == 'overview' ? 'CAT005' : entry.id)}',
            size: size,
            semanticLabel: semanticLabel),
        // Tutto il resto: la propria icona; data.icon = icona del gruppo (29/12/2026: cavalcature,
        // veicoli e navi EQG001–002, tabelle dell'equipaggiamento EQT → EQG001–010).
        _ => ItemIcon(itemId: '${entry.data['icon'] ?? entry.id}', size: size, semanticLabel: semanticLabel),
      };
}
