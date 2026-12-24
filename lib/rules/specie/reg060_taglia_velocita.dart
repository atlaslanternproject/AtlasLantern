// REG060 — Taglia, velocità e scurovisione della specie (cartella: specie).
// Regola: la specie stabilisce tipo di creatura, taglia e Velocità. Se ha due taglie (Umano,
//   Tiefling) si sceglie Piccola o Media quando si sceglie la specie. Una scelta interna può
//   cambiare i numeri: l'Elfo dei boschi ha Velocità 35 piedi, il Drow Scurovisione 120 piedi.
//   Forma Grande del Goliath (dal 5º livello): taglia Grande e Velocità +10 piedi finché dura.
// Fonte: SRD 5.2.1 pp. 83-86 (inglese), "Parts of a Species" e le schede delle specie.
// Esempio: Tiefling → Media o Piccola a scelta; Elfo dei boschi → 35 piedi; Drow → 120 piedi.
// Dati: data.sizes, data.speed, tratto "darkvision" e opzioni di data.choice (species_data.dart).
// Test: test/rules/specie/reg060_taglia_velocita_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import '../carico/reg031_carico.dart';
import 'species_data.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg060Info = RuleInfo(code: 'REG060', folder: 'specie', file: 'reg060_taglia_velocita', srdPage: 84);

/// La taglia si sceglie solo se la specie ne ha più di una.
bool speciesSizeIsChoice(SpeciesData s) => s.sizes.length > 1;

/// Taglia del personaggio: l'unica della specie, oppure quella scelta fra le ammesse;
/// null se la scelta manca o non è ammessa (l'interfaccia chiede di sceglierla).
CreatureSize? speciesSize(SpeciesData s, {CreatureSize? chosen}) {
  if (!speciesSizeIsChoice(s)) return s.sizes.single;
  return s.sizes.contains(chosen) ? chosen : null;
}

/// Velocità in piedi, con l'opzione scelta (es. Elfo dei boschi) e Forma Grande attiva.
int speciesSpeed(SpeciesData s, {String? option, bool largeForm = false}) {
  final base = (s.option(option)?.raw['speed'] as num?)?.toInt() ?? s.speed;
  final bonus = largeForm ? ((s.trait('largeForm')?.raw['speedBonus'] as num?)?.toInt() ?? 0) : 0;
  return base + bonus;
}

/// Raggio della Scurovisione in piedi (null = la specie non ce l'ha); l'opzione può allungarlo.
int? speciesDarkvision(SpeciesData s, {String? option}) =>
    (s.option(option)?.raw['darkvision'] as num?)?.toInt() ?? (s.trait('darkvision')?.raw['range'] as num?)?.toInt();
