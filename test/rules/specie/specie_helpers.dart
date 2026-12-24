// Aiuto ai test delle regole delle specie (24/12/2026): dati veri del pacchetto species.
import 'package:atlaslantern_flutter/rules/rules.dart';
import '../fondamenta_helpers.dart';

/// Dati della specie [id] (SPC002…SPC010) letti dal pacchetto vero.
SpeciesData species(String id) =>
    SpeciesData.fromData(packEntries('species_srd.json', speciesType).singleWhere((e) => e.id == id).data)!;
