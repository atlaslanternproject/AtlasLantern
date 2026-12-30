// COMPENDIO — QUALE icona usa una voce (29/12/2026, Parte 9; estratto da entry_icon.dart senza
// cambiarlo): il tipo di disegno (incantesimo, elemento, simbolo del danno) e il codice del file.
// Lo usano EntryIcon (che la disegna) e la pagina "Cosa manca" (che controlla se il file c'è).
// Se una voce mostra l'icona sbagliata: cambiare qui, vale per tutta l'app.
import 'compendium_entry.dart';
import 'glossary.dart' show glossaryIcon;

/// Icona unica di tutte le lingue (assets/models/items/LNG000.png e la versione chiara).
const String languageIconId = 'LNG000';

/// Icona del riquadro Regole, per una regola senza argomento.
const String ruleFallbackIcon = 'CAT002';

enum EntryIconKind { spell, item, damage }

/// Disegno e codice dell'icona di [e].
({EntryIconKind kind, String id}) entryIconRef(CompendiumEntry e) {
  final d = e.data;
  return switch (e.type) {
    'spell' => (kind: EntryIconKind.spell, id: e.id),
    // Dati di tiro (24/12/2026): l'icona del loro incantesimo, niente file nuovi.
    'spell_action' => (kind: EntryIconKind.spell, id: '${d['spell']}'),
    // Regole (29/12/2026): l'icona del loro argomento (RGT001–RGT011), non una per regola.
    'rule' => (kind: EntryIconKind.item, id: '${d['icon'] ?? ruleFallbackIcon}'),
    'damage_type' => (kind: EntryIconKind.damage, id: '${d['code']}'),
    'language' => (kind: EntryIconKind.item, id: languageIconId),
    // Glossario (29/12/2026): l'icona della voce richiamata (data.icon), altrimenti CAT004.
    'glossary' => (kind: EntryIconKind.item, id: '${d['icon'] ?? glossaryIcon}'),
    // Piani (29/12/2026, solo pacchetto privato): la loro icona; la voce generale usa CAT005.
    'plane' => (kind: EntryIconKind.item, id: '${d['icon'] ?? (d['group'] == 'overview' ? 'CAT005' : e.id)}'),
    // Tutto il resto: la propria icona; data.icon = icona del gruppo (29/12/2026: cavalcature,
    // veicoli e navi EQG001–002, tabelle dell'equipaggiamento EQT → EQG001–010).
    _ => (kind: EntryIconKind.item, id: '${d['icon'] ?? e.id}'),
  };
}
