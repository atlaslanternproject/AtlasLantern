// COMPENDIO — categorie dell'ingresso (Q11-3, mockup Compendio): ognuna raccoglie uno o
// più tipi di voce e ha un'icona già presente nell'app (incantesimi o elementi di
// gioco). Il numero di voci si conta dai pacchetti: con 0 voci la categoria è
// "in arrivo". Per aggiungere una categoria: una riga qui + il nome nelle traduzioni
// (compCategoryName). Solo Dart puro.
import 'compendium_entry.dart';

enum CompendiumCategory {
  spells(['spell'], 'SPL162'),
  items(['item', 'weapon', 'armor', 'tool', 'gear', 'magicItem', 'equipment_table'], 'OBJ001'),
  conditions(['condition'], 'CND001'),
  // Mockup del 28/12/2026 (regola 7 di Yato): solo le 12 classi; le sottoclassi si aprono dalla
  // loro classe (class_view.dart) e la ricerca le trova lo stesso (global_search.dart).
  classes(['class'], 'CLS001'),
  species(['species'], 'SPC001'),
  backgrounds(['background'], 'BCK001'),
  feats(['feat'], 'TLN001'),
  // Mostri e creature (29/12/2026): le 102 schede SRD (CRE001–102) e, per chi le vede, le private.
  monsters(['monster'], 'CAT001'),
  // Proprietà e padronanze delle armi (23/12/2026): voci di regola, collegate alle armi.
  // Lingue (24/12/2026): anche loro qui, finché non sono collegate al personaggio.
  rules(['ability', 'skill', 'damage_type', 'coin', 'rule', 'weapon_property', 'weapon_mastery', 'language'], 'AST002'),
  // Glossario delle regole (29/12/2026): termini SRD in ordine alfabetico, icona CAT004.
  glossary(['glossary'], 'CAT004'),
  // Multiverso (29/12/2026): i piani (PNI) sono SOLO nel pacchetto privato: senza voci il riquadro
  // non si mostra (niente "In arrivo" per gli ospiti e per chi non è nella lista del gruppo).
  multiverse(['plane'], 'CAT005', hiddenWhenEmpty: true);

  const CompendiumCategory(this.types, this.iconId, {this.hiddenWhenEmpty = false});

  /// Senza voci il riquadro non si vede (categorie fatte solo di contenuti privati).
  final bool hiddenWhenEmpty;

  /// Tipi di voce ('spell', 'condition'…) della categoria.
  final List<String> types;

  /// Codice dell'icona (SPL… = incantesimi, altrimenti elementi di gioco); null = icona
  /// dell'interfaccia.
  final String? iconId;

  bool contains(CompendiumEntry e) => types.contains(e.type);

  /// Categoria di una voce (null se il tipo non è in nessuna).
  static CompendiumCategory? of(CompendiumEntry e) =>
      CompendiumCategory.values.where((c) => c.contains(e)).firstOrNull;
}
