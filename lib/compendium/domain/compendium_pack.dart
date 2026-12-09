// COMPENDIO — un pacchetto di voci (Questionario 9, 08/12/2026): JSON con versione,
// generato SOLO da tool/build_compendium.dart (mai scritto a mano).
// Pubblici (SRD 5.2) dentro l'app in assets/compendium/; il privato su Storage.
// [extraAliases] (solo pacchetti PRIVATI, 09/12/2026): nomi in più cercabili per voci di
// altri pacchetti (es. il nome con il mago di un incantesimo SRD). Non cambiano la voce.
// Solo Dart puro.
import 'compendium_entry.dart';

class CompendiumPack {
  const CompendiumPack({
    required this.pack,
    required this.source,
    required this.version,
    required this.entries,
    this.attribution,
    this.extraAliases = const {},
  });

  /// Nome del pacchetto: 'spells', 'conditions', …
  final String pack;
  final EntrySource source;

  /// Cresce a ogni nuova generazione con contenuti cambiati.
  final int version;
  final List<CompendiumEntry> entries;

  /// Attribuzione CC-BY-4.0 (obbligatoria per l'SRD), mostrata nei Crediti.
  final String? attribution;

  /// Codice della voce → lingua → nomi in più da cercare (solo nel pacchetto privato).
  final Map<String, Map<String, List<String>>> extraAliases;

  factory CompendiumPack.fromJson(Map<String, Object?> j) => CompendiumPack(
        pack: j['pack']! as String,
        source: EntrySource.values.byName(j['source']! as String),
        version: j['version']! as int,
        attribution: j['attribution'] as String?,
        extraAliases: {
          for (final MapEntry(:key, :value) in (j['extraAliases'] as Map? ?? const {}).entries)
            key as String: {
              for (final MapEntry(key: lang, value: list) in (value as Map).entries)
                lang as String: (list as List).cast<String>(),
            },
        },
        entries: [
          for (final e in j['entries']! as List) CompendiumEntry.fromJson(Map<String, Object?>.from(e as Map)),
        ],
      );

  Map<String, Object?> toJson() => {
        'pack': pack,
        'source': source.name,
        'version': version,
        if (attribution != null) 'attribution': attribution,
        if (extraAliases.isNotEmpty) 'extraAliases': extraAliases,
        'entries': [for (final e in entries) e.toJson()],
      };
}

/// Attribuzione dell'SRD 5.2.1 (testo richiesto dalla licenza CC-BY-4.0), copiata esattamente
/// dalle "Legal Information" del PDF inglese (09/12/2026). Il nome resta srd52Attribution.
/// La versione italiana è nei Crediti (infoCreditsBody).
const String srd52Attribution =
    'This work includes material from the System Reference Document 5.2.1 (“SRD 5.2.1”) by Wizards of the Coast LLC, available at https://www.dndbeyond.com/srd. The SRD 5.2.1 is licensed under the Creative Commons Attribution 4.0 International License, available at https://creativecommons.org/licenses/by/4.0/legalcode.';
