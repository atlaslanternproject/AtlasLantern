// Aiuto ai test delle regole di talenti e background (24/12/2026): voci vere dei pacchetti.
import '../fondamenta_helpers.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';

CompendiumEntry feat(String id) => packEntries('feats_srd.json', 'feat').singleWhere((e) => e.id == id);

CompendiumEntry background(String id) => packEntries('backgrounds_srd.json', 'background').singleWhere((e) => e.id == id);
