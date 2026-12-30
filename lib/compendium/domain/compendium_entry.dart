// COMPENDIO — forma di una voce (Questionario 9, 08/12/2026).
// - `id` = il nostro codice, fisso per sempre e uguale al nome dell'icona
//   (SPL162, CAN005, CND001…); `slug` tecnico leggibile (spell.fireball), mai mostrato.
// - `source`: srd52 (pubblico) / privato (solo pacchetto privato) / homebrew.
// - `status`: bozza / approvata (l'app normale mostra solo le approvate).
// - `version` cresce da sola a ogni correzione (la calcola tool/build_compendium.dart).
// - `data`: solo valori per le regole (numeri e codici; unità in piedi/libbre).
// Regola fissa: l'originale non si modifica MAI; personaggi e campagne usano
// istanze (entry_instance.dart). Solo Dart puro (lo usa anche lo script).

enum EntrySource { srd52, privato, homebrew }

enum EntryStatus { bozza, approvata }

class CompendiumEntry {
  const CompendiumEntry({
    required this.id,
    required this.slug,
    required this.type,
    required this.source,
    required this.status,
    required this.version,
    required this.name,
    this.aliases = const {},
    this.data = const {},
    this.text = const {},
    this.higherLevels = const {},
    this.links = const [],
  });

  final String id;
  final String slug;

  /// 'spell', 'condition', 'item', 'weapon', …
  final String type;
  final EntrySource source;
  final EntryStatus status;
  final int version;

  /// {'it': 'Palla di fuoco', 'en': 'Fireball'}
  final Map<String, String> name;

  /// Alias scritti a mano per la ricerca: {'it': ['pdf'], 'en': ['fire ball']}
  final Map<String, List<String>> aliases;
  final Map<String, Object?> data;

  /// Testo per lingua; collegamenti scritti come [[CND012]].
  final Map<String, String> text;

  /// "Ai livelli superiori" (solo incantesimi), per lingua.
  final Map<String, String> higherLevels;
  final List<String> links;

  bool get isApproved => status == EntryStatus.approvata;

  /// Nome nella lingua scelta; se manca, quello inglese (mai vuoto).
  String displayName(String lang) {
    final v = name[lang];
    return (v == null || v.isEmpty) ? (name['en'] ?? id) : v;
  }

  /// Presentazione breve (classi, background, specie: data.intro), null se manca nella lingua.
  String? introIn(String lang) {
    final v = switch (data['intro']) { final Map m => m[lang], _ => null };
    return v is String && v.isNotEmpty ? v : null;
  }

  /// Testo nella lingua scelta, o null se non ancora scritto ("testo in arrivo").
  String? textIn(String lang) {
    final v = text[lang];
    return (v == null || v.trim().isEmpty) ? null : v;
  }

  factory CompendiumEntry.fromJson(Map<String, Object?> j) => CompendiumEntry(
        id: j['id']! as String,
        slug: j['slug']! as String,
        type: j['type']! as String,
        source: EntrySource.values.byName(j['source']! as String),
        status: EntryStatus.values.byName((j['status'] ?? 'bozza') as String),
        version: (j['version'] ?? 1) as int,
        name: Map<String, String>.from(j['name']! as Map),
        aliases: (j['aliases'] as Map? ?? const {})
            .map((k, v) => MapEntry(k as String, List<String>.from(v as List))),
        data: Map<String, Object?>.from(j['data'] as Map? ?? const {}),
        text: Map<String, String>.from(j['text'] as Map? ?? const {}),
        higherLevels: Map<String, String>.from(j['higherLevels'] as Map? ?? const {}),
        links: List<String>.from(j['links'] as List? ?? const []),
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'slug': slug,
        'type': type,
        'source': source.name,
        'status': status.name,
        'version': version,
        'name': name,
        'aliases': aliases,
        'data': data,
        'text': text,
        if (higherLevels.isNotEmpty) 'higherLevels': higherLevels,
        'links': links,
      };

  CompendiumEntry copyWith({EntryStatus? status, int? version, Map<String, List<String>>? aliases}) => CompendiumEntry(
        id: id, slug: slug, type: type, source: source,
        status: status ?? this.status, version: version ?? this.version,
        name: name, aliases: aliases ?? this.aliases, data: data, text: text,
        higherLevels: higherLevels, links: links,
      );
}
