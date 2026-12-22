// Colori fissi della mappa della Home (Q11-4, 09/12/2026, dal mockup Main): la luce
// calda delle finestre e il fuoco della Fucina, uguali in tutti gli stili (sono
// "luci accese", non colori del tema). Il resto della mappa usa la tavolozza
// (accento dello stile, superfici, testi). Solo decorativi: mai testo sopra.
// Se le finestre si vedono poco nel tema chiaro: scurire mapLamp.
import 'package:flutter/painting.dart';

/// Luce delle finestre e della lanterna.
const Color mapLamp = Color(0xFFE8B964);

/// Fuoco della Fucina.
const Color mapFire = Color(0xFFFF9D5C);

/// Scintille della Fucina.
const Color mapSpark = Color(0xFFFFD27A);
