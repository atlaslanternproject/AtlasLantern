// Colori delle CATEGORIE della Biblioteca (correzioni del 09/12/2026, punto 5, dal
// mockup Compendio): alone dell'icona, sfumatura e bordo del riquadro. Uguali in
// tutti gli stili, una serie per il tema scuro (quella del mockup) e una più scura
// per il chiaro. Solo decorativi: il NOME della categoria è sempre scritto con i
// colori dei testi del tema, quindi non serve contrasto sul testo.
// Chiavi = nomi di CompendiumCategory. Se una categoria non si distingue: cambiare qui.
import 'package:flutter/painting.dart';

const Map<String, Color> _dark = {
  'spells': Color(0xFFB88CFF),
  'items': Color(0xFFE8B964),
  'conditions': Color(0xFFFF8C8C),
  'classes': Color(0xFF8FCBFF),
  'species': Color(0xFF8FE08A),
  'backgrounds': Color(0xFFE8D9B5),
  'feats': Color(0xFFF08BD8),
  'monsters': Color(0xFFFF7A3D),
  'rules': Color(0xFFC3D0DC),
};

const Map<String, Color> _light = {
  'spells': Color(0xFF7A4FD0),
  'items': Color(0xFF8A6418),
  'conditions': Color(0xFFB03A3A),
  'classes': Color(0xFF1F6FB0),
  'species': Color(0xFF2E7D32),
  'backgrounds': Color(0xFF7A6A45),
  'feats': Color(0xFFA3398C),
  'monsters': Color(0xFFB8501A),
  'rules': Color(0xFF5A6B7C),
};

/// Colore della categoria [name] (es. 'spells'); grigio delle regole se sconosciuta.
Color categoryColor(String name, {required bool light}) =>
    (light ? _light : _dark)[name] ?? (light ? _light : _dark)['rules']!;
