// Colori fissi della mascotte Lucien (Q11-2, 08/12/2026): il viola della sua magia
// (aura delle espressioni "magia" e "grimorio"), uguale in tutti gli stili perché è
// il colore del personaggio, come la fiamma viola dell'immagine.
// Gli altri effetti (scintille, !, ?, gocce) usano i colori del tema (atlas_palette).
// Se l'aura si vede troppo o troppo poco: cambiare mascotAuraAlpha.
import 'package:flutter/painting.dart';

/// Viola della magia di Lucien (dal mockup LucienVettoriale).
const Color mascotMagic = Color(0xFFB88CFF);

/// Opacità massima dell'aura (pulsa tra metà e questo valore).
const double mascotAuraAlpha = 0.55;

/// Pelle e ciglia di Lucien: servono solo alle palpebre e alla bocca SPERIMENTALI
/// (mascot_live_face.dart, dietro l'interruttore sviluppatore).
const Color mascotSkin = Color(0xFFF7E6E4);
const Color mascotLash = Color(0xFF241628);
