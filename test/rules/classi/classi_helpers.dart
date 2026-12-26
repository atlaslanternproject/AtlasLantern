// Aiuto ai test delle regole delle classi (24/12/2026): dati veri del pacchetto classes.
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import '../fondamenta_helpers.dart';

/// Voci delle classi del pacchetto vero (CLS001…).
List<CompendiumEntry> classEntries() => packEntries('classes_srd.json', classType);

/// Dati della classe [id] (CLS001…CLS012).
ClassData klass(String id) => ClassData.fromData(classEntries().singleWhere((e) => e.id == id).data)!;

/// Slot degli incantatori completi, livelli 1–20 (SRD 5.2.1, tabelle di Bardo, Chierico,
/// Druido, Mago e Stregone: tutte uguali).
const List<List<int>> fullCasterSlots = [
  [2], [3], [4, 2], [4, 3], [4, 3, 2], [4, 3, 3], [4, 3, 3, 1], [4, 3, 3, 2], [4, 3, 3, 3, 1], [4, 3, 3, 3, 2],
  [4, 3, 3, 3, 2, 1], [4, 3, 3, 3, 2, 1], [4, 3, 3, 3, 2, 1, 1], [4, 3, 3, 3, 2, 1, 1], [4, 3, 3, 3, 2, 1, 1, 1],
  [4, 3, 3, 3, 2, 1, 1, 1], [4, 3, 3, 3, 2, 1, 1, 1, 1], [4, 3, 3, 3, 3, 1, 1, 1, 1], [4, 3, 3, 3, 3, 2, 1, 1, 1],
  [4, 3, 3, 3, 3, 2, 2, 1, 1],
];

/// Una riga di slot allungata a 9 valori.
List<int> nine(List<int> r) => [...r, ...List.filled(9 - r.length, 0)];
