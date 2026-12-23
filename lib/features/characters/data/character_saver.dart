// PERSONAGGI — salvare una modifica senza mai perderla in silenzio (F5.2, 22/12/2026).
// 1. Controlla i dati come le regole del server (character_validation.dart): se non
//    vanno, NON li manda e registra il problema.
// 2. Manda solo i campi cambiati. Senza rete il Future aspetta (la modifica è già nella
//    copia sul dispositivo): l'interfaccia non deve aspettarlo.
// 3. Se il server rifiuta, registra il problema (con il personaggio prima e dopo):
//    l'avviso lo mostra save_issue_message.dart, l'uscita lo segnala.
// 4. create (F5.3): un personaggio nuovo, con gli stessi controlli; se non riesce
//    l'avviso ha isNew e "Riprova" lo crea di nuovo per intero.
// Le funzioni [write], [writeNew] e [report] si passano da fuori: così si prova senza Firebase.
import 'package:firebase_core/firebase_core.dart';

import '../domain/character.dart';
import '../domain/character_changes.dart';
import '../domain/character_validation.dart';
import '../domain/save_issue.dart';

typedef FieldsWriter = Future<void> Function(String characterId, Map<String, Object?> fields);
typedef NewWriter = Future<void> Function(Character character);

class CharacterSaver {
  CharacterSaver({required this.write, required this.report, this.writeNew, DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final FieldsWriter write;

  /// Scrive un personaggio nuovo per intero (null nei test che non creano).
  final NewWriter? writeNew;
  final void Function(SaveIssue issue) report;
  final DateTime Function() _now;

  /// Salva il passaggio [before] → [after]; false se non è stato salvato (avviso registrato).
  Future<bool> save(Character before, Character after) async {
    final problems = validateCharacter(after);
    if (problems.isNotEmpty) {
      _report(before, after, '$saveIssueInvalid:${problems.first}');
      return false;
    }
    return send(before, after, changedFields(before, after));
  }

  /// Manda [fields] già pronti (es. un "Annulla"); in caso di rifiuto registra il problema.
  Future<bool> send(Character before, Character after, Map<String, Object?> fields) async {
    if (fields.isEmpty) return true;
    return _guard(before, after, () => write(after.id, fields));
  }

  /// Crea [c]; false se non è stato salvato (avviso registrato, con isNew).
  Future<bool> create(Character c) async {
    final problems = validateCharacter(c);
    if (problems.isNotEmpty) {
      _report(c, c, '$saveIssueInvalid:${problems.first}', isNew: true);
      return false;
    }
    return _guard(c, c, () => writeNew!(c), isNew: true);
  }

  Future<bool> _guard(Character before, Character after, Future<void> Function() run, {bool isNew = false}) async {
    try {
      await run();
      return true;
    } on FirebaseException catch (e) {
      _report(before, after, e.code, isNew: isNew);
    } catch (_) {
      _report(before, after, 'unknown', isNew: isNew);
    }
    return false;
  }

  void _report(Character before, Character after, String reason, {bool isNew = false}) => report(
        SaveIssue(characterId: after.id, before: before, after: after, reason: reason, at: _now(), isNew: isNew),
      );
}
