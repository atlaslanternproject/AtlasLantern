// CREAZIONE — "Conferma": dalla bozza al personaggio salvato, UNICO per tutte le strade
// (30/12/2026). In ordine:
// 1. accesso, elenco caricato e massimo 20 personaggi;
// 2. la bozza diventa un personaggio (creation_result.dart) e passa gli stessi controlli delle
//    regole del server (character_validation.dart);
// 3. si scrive. Un doppio tocco aspetta lo stesso salvataggio: ne nasce uno solo;
// 4. la bozza si cancella SOLO quando il server ha accettato; se rifiuta resta tutto.
// 5. il ritratto parte solo DOPO il sì del server (portrait_outbox.dart): se non arriva il
//    personaggio è comunque salvo.
// Senza rete, come le altre scritture dell'app: il personaggio è già sul dispositivo e parte dopo.
// La bozza ricorda il suo codice (savedId): premere di nuovo Conferma non ne crea un altro. Se
// l'app si chiude mentre si aspetta, alla riapertura [CreationSaver.resume] chiede al server com'è finita.
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../characters/data/portrait_outbox.dart';
import '../../characters/data/save_issue_store.dart';
import '../../characters/domain/character.dart';
import '../../characters/domain/character_validation.dart';
import '../../characters/providers/character_providers.dart';
import '../domain/creation_result.dart';
import '../domain/creation_view.dart';
import 'creation_draft_provider.dart';
import 'creation_portrait_provider.dart';

/// Quanto si aspetta la risposta del server prima di aprire comunque la scheda (senza rete).
const Duration _patience = Duration(seconds: 3);

/// Perché non si è salvato (testo: creationSaveProblem).
enum CreationSaveProblem { account, loading, full, invalid, denied, other }

class CreationSaveResult {
  const CreationSaveResult.saved(String this.id) : problem = null, code = null;
  const CreationSaveResult.failed(CreationSaveProblem this.problem, {this.code}) : id = null;

  final String? id;
  final CreationSaveProblem? problem;

  /// Codice tecnico da mostrare in piccolo.
  final String? code;
}

final creationSaverProvider = Provider<CreationSaver>(CreationSaver.new);

class CreationSaver {
  CreationSaver(this._ref);

  final Ref _ref;
  Future<CreationSaveResult>? _running;

  /// Salvataggi di questa apertura dell'app che aspettano ancora il server.
  final Set<String> _waiting = {};

  /// Una bozza rimasta in attesa da un'apertura precedente: si chiede al server se è arrivata.
  Future<void> resume() async {
    final uid = _ref.read(currentUidProvider), id = _ref.read(creationDraftProvider).savedId;
    if (uid == null || id == null || !_waiting.add(id)) return;
    try {
      await _settle(id, await _ref.read(characterRepositoryProvider).isOnServer(uid, id));
    } catch (_) {
      // Senza risposta la bozza resta com'è: si riprova la prossima volta.
    } finally {
      _waiting.remove(id);
    }
  }

  Future<CreationSaveResult> save(CreationView v, {required String lang}) =>
      _running ??= _save(v, lang).whenComplete(() => _running = null);

  Future<CreationSaveResult> _save(CreationView v, String lang) async {
    final uid = _ref.read(currentUidProvider);
    if (uid == null) return const CreationSaveResult.failed(CreationSaveProblem.account);
    final listing = _ref.read(characterListProvider).value;
    if (listing == null) return const CreationSaveResult.failed(CreationSaveProblem.loading);
    final before = v.draft.savedId;
    if (before != null && listing.byId(before) != null) {
      unawaited(resume()); // la bozza si chiude solo se il server ce l'ha davvero
      return CreationSaveResult.saved(before);
    }
    if (!listing.canCreate) return const CreationSaveResult.failed(CreationSaveProblem.full);

    final id = _ref.read(characterRepositoryProvider).newId(uid);
    final Character character;
    try {
      character = characterFromDraft(v, id: id, lang: lang);
    } catch (_) {
      // Un oggetto del pacchetto che non è in Biblioteca, un dato mancante…: niente a metà.
      return const CreationSaveResult.failed(CreationSaveProblem.invalid);
    }
    final problems = validateCharacter(character);
    if (problems.isNotEmpty) return CreationSaveResult.failed(CreationSaveProblem.invalid, code: problems.join(', '));

    final drafts = _ref.read(creationDraftProvider.notifier);
    await drafts.update((d) => d.withSavedId(id));
    _waiting.add(id);
    final sent = _ref.read(characterSaverProvider).create(character).whenComplete(() => _waiting.remove(id));
    await _holdPortrait(id);
    final answer = await _answer(sent);
    if (answer == null) {
      // Nessuna risposta (senza rete): la bozza aspetta l'esito, l'avviso di un rifiuto è quello comune.
      unawaited(sent.then((ok) => _settle(id, ok)));
      return CreationSaveResult.saved(id);
    }
    await _settle(id, answer);
    if (answer) return CreationSaveResult.saved(id);
    // L'errore si dice qui e la bozza c'è ancora: niente secondo avviso nella Taverna.
    final issues = _ref.read(saveIssuesProvider.notifier);
    final issue = (await issues.loaded()).where((i) => i.characterId == id).firstOrNull;
    if (issue != null) await issues.remove(issue);
    final denied = issue?.reason == 'permission-denied';
    return CreationSaveResult.failed(denied ? CreationSaveProblem.denied : CreationSaveProblem.other, code: issue?.reason);
  }

  Future<bool?> _answer(Future<bool> sent) {
    final done = Completer<bool?>();
    void finish(bool? v) => done.isCompleted ? null : done.complete(v);
    final timer = Timer(_patience, () => finish(null));
    sent.then((ok) {
      timer.cancel();
      finish(ok);
    });
    return done.future;
  }

  /// Esito del server: accettato = via la bozza; rifiutato = la bozza torna libera.
  Future<void> _settle(String id, bool ok) async {
    final outbox = _ref.read(portraitOutboxProvider.notifier);
    if (!ok) await outbox.drop(id);
    if (_ref.read(creationDraftProvider).savedId == id) {
      // Altrimenti nel frattempo è un'altra bozza.
      final drafts = _ref.read(creationDraftProvider.notifier);
      if (ok) {
        await _holdPortrait(id);
        await _ref.read(creationPortraitProvider.notifier).set(null);
      }
      await (ok ? drafts.clear() : drafts.update((d) => d.withSavedId(null)));
    }
    if (ok) unawaited(outbox.flush());
  }

  /// Mette il ritratto della bozza in attesa per il personaggio [id].
  Future<void> _holdPortrait(String id) async {
    final portraits = _ref.read(creationPortraitProvider.notifier);
    await portraits.loaded;
    final jpeg = _ref.read(creationPortraitProvider);
    if (jpeg == null) return;
    try {
      await _ref.read(portraitOutboxProvider.notifier).hold(id, jpeg);
    } catch (_) {
      // Memoria del dispositivo piena: resta in attesa finché l'app è aperta.
    }
  }
}
