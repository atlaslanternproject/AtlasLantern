// COMPENDIO — dati della MAPPA DEL MULTIVERSO (29/12/2026, Parte 5), letti SOLO dai file del
// pacchetto privato (core/widgets/icons/private_pictures.dart): "map_data.json" con {views, texts}
// e le immagini "map_<vista>_<dark|light>.webp". Nessun nome di piano nel codice: tutto viene dai
// dati. Viste: "computer" (tutto insieme) e, sul telefono, "interni", "esterni", "terre".
// texts[chiave]: it, en, completo_it/en, codice (voce PNI), allineamento_it/en, citta (chiave della
// città portale), conduce_a (per le città: il codice del piano). Solo Dart (niente widget).
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/painting.dart';
import '../../../core/widgets/icons/private_pictures.dart';
import '../../../core/widgets/maps/zone_map.dart';

const List<String> phoneMapViews = ['interni', 'esterni', 'terre'];
const String computerMapView = 'computer';

class MultiverseMapData {
  MultiverseMapData(this.views, this.texts);
  final Map views;
  final Map texts;

  /// Dati dai file privati; null se mancano (ospiti, chi non è nella lista, non ancora scaricati).
  static MultiverseMapData? load(Map<String, Uint8List> files) {
    final raw = files['map_data.json'];
    if (raw == null) return null;
    try {
      final m = jsonDecode(utf8.decode(raw)) as Map;
      return MultiverseMapData(m['views'] as Map, m['texts'] as Map);
    } catch (_) {
      return null;
    }
  }

  Map? text(String key) => texts[key] as Map?;

  String name(String key, String lang, {bool full = false}) {
    final t = text(key) ?? const {};
    return '${(full ? t['completo_$lang'] ?? t['completo_it'] : null) ?? t[lang] ?? t['it'] ?? key}';
  }

  /// Immagine della vista nel tema scelto, o null.
  static Uint8List? image(Map<String, Uint8List> files, String view, bool light) =>
      files['map_${view}_${light ? 'light' : 'dark'}.webp'] ?? PrivatePictures.of('map_${view}_dark.webp');

  (double, double) size(String view) {
    final v = views[view] as Map;
    return ((v['larghezza'] as num).toDouble(), (v['altezza'] as num).toDouble());
  }

  List<MapZone> zones(String view, String lang) => [
        for (final z in ((views[view] as Map)['zone'] as List).cast<Map>())
          MapZone(key: '${z['chiave']}', x: (z['x'] as num).toDouble(), y: (z['y'] as num).toDouble(),
              radius: (z['raggio'] as num).toDouble(), label: name('${z['chiave']}', lang, full: true)),
      ];

  List<MapLabel> labels(String view, String lang, bool light) {
    Color hex(Object? c) {
      final s = '${(c as Map?)?[light ? 'chiaro' : 'scuro'] ?? '#FFFFFF'}'.replaceFirst('#', '');
      return Color(int.parse('FF$s', radix: 16));
    }

    return [
      for (final s in ((views[view] as Map)['scritte'] as List).cast<Map>())
        MapLabel(
          text: name('${s['chiave']}', lang),
          x: (s['x'] as num).toDouble(),
          y: (s['y'] as num).toDouble(),
          size: (s['misura'] as num).toDouble(),
          lines: (s['righe'] as num?)?.toInt() ?? 1,
          title: s['carattere'] == 'Cinzel',
          weight: (s['peso'] as num?)?.toInt() ?? 600,
          color: hex(s['colore']),
          halo: hex(s['alone']),
        ),
    ];
  }

  /// Codice della voce PNI di una chiave: il suo, o (città portale) quello del piano a cui conduce.
  String? code(String key) => (text(key)?['codice'] ?? text(key)?['conduce_a']) as String?;
}
