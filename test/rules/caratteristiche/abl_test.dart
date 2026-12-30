// ABL001–ABL018 (lib/rules/caratteristiche/abl.dart): ogni abilità punta alla sua
// caratteristica (AST) uguale nei dati, nei collegamenti e nel codice.
import 'package:atlaslantern_flutter/rules/caratteristiche/abl.dart';
import 'package:atlaslantern_flutter/rules/caratteristiche/ast.dart';
import 'package:flutter_test/flutter_test.dart';
import '../fondamenta_helpers.dart';

void main() {
  final entries = packEntries('rules_srd.json', 'skill');

  test('18 abilità con codice, caratteristica e collegamento coerenti', () {
    expect(entries.length, 18);
    for (final e in entries) {
      final a = Abl.byCode(e.id)!;
      expect(a.name, e.data['code'], reason: e.id);
      expect(a.ast.code, e.data['ability'], reason: e.id);
      // 29/12/2026 (Parte 7): prima la caratteristica, poi i nomi trovati nel testo.
      expect(e.links.first, a.ast.code, reason: e.id);
    }
  });

  test('esempi: Furtività è Destrezza, Percezione è Saggezza, Atletica è Forza', () {
    expect(Abl.stealth.code, 'ABL005');
    expect(Abl.stealth.ast, Ast.dex);
    expect(Abl.perception.ast, Ast.wis);
    expect(Abl.athletics.ast, Ast.str);
    expect(Abl.values.where((a) => a.ast == Ast.con), isEmpty); // nessuna abilità di Costituzione
  });

  // 22/12/2026: Furtività e Sopravvivenza (assenti nell'SRD IT) hanno una traduzione NON
  // ufficiale, segnata in data.unofficialText; tutte le altre il testo dell'SRD italiano.
  test('testo italiano per tutte; non ufficiale solo per Furtività e Sopravvivenza', () {
    final missing = [for (final e in entries) if (!(e.text['it']?.isNotEmpty ?? false)) e.id];
    expect(missing, isEmpty);
    final unofficial = [for (final e in entries) if (e.data['unofficialText'] != null) e.id];
    expect(unofficial, ['ABL005', 'ABL017']);
  });
}
