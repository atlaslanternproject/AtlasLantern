// COMPENDIO — colore della cornice di una voce (F4, 09/12/2026), UNICO per carta della
// griglia, riga dell'elenco e carta aperta: scuola (incantesimi), tipo di danno, rarità
// (oggetti magici) o categoria (oggetti comuni). null = bordo del tema.
// Se una voce ha il colore sbagliato: controllare l'ordine qui sotto.
import 'package:flutter/material.dart';
import '../../core/theme/atlas_damage_colors.dart';
import '../../core/theme/atlas_item_colors.dart';
import '../../core/theme/atlas_school_colors.dart';
import '../domain/compendium_entry.dart';

Color? entryColor(CompendiumEntry e, {required bool light}) =>
    schoolColor(e.data['school'], light: light) ??
    (e.type == 'damage_type' ? damageColor(e.data['code'], light: light) : null) ??
    (e.type == 'item' ? itemColor(e.data, light: light) : null);
