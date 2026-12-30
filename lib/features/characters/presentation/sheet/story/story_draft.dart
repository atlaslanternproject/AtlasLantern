// SCHEDA, STORIA — salvataggio dei testi mentre si scrivono (30/12/2026). Il campo `story` esiste
// già nelle regole online: qui non cambia la forma dei dati. Si salva da solo [storyTypingPause]
// dopo l'ultima lettera, quando si lascia la pagina e quando l'app va in secondo piano: pochi
// salvataggi (costi) e niente testo perso. Si scrivono solo i campi cambiati (character_changes).
// Finché un campo ha modifiche in corso, ciò che arriva dal server non lo tocca.
import 'dart:async';
import '../../../domain/character.dart';

/// Pausa prima di salvare (se salva troppo spesso: alzare qui).
const Duration storyTypingPause = Duration(milliseconds: 1500);

class StoryDraft {
  StoryDraft(this._character, this._save) : texts = {..._character.base.story};

  /// Salva da [before] ad [after].
  final void Function(Character before, Character after) _save;
  Character _character;

  /// Testi a schermo, anche non ancora salvati.
  final Map<String, String> texts;
  final Set<String> _dirty = {};
  Timer? _timer;

  void write(String id, String text, {bool now = false}) {
    texts[id] = text;
    _dirty.add(id);
    _timer?.cancel();
    if (now) return flush();
    _timer = Timer(storyTypingPause, flush);
  }

  /// Il personaggio è cambiato (salvataggio riuscito o modifica da un altro dispositivo).
  void sync(Character c) {
    _character = c;
    for (final id in {...texts.keys, ...c.base.story.keys}) {
      final saved = c.base.story[id] ?? '';
      // Uno spazio in fondo appena scritto non si toglie sotto le dita.
      if (!_dirty.contains(id) && (texts[id] ?? '').trim() != saved) texts[id] = saved;
    }
  }

  void flush() {
    _timer?.cancel();
    _timer = null;
    if (_dirty.isEmpty) return;
    final story = {..._character.base.story, for (final id in _dirty) id: (texts[id] ?? '').trim()}..removeWhere((_, v) => v.isEmpty);
    _dirty.clear();
    final before = _character;
    _character = before.copyWith(base: before.base.copyWith(story: story));
    _save(before, _character);
  }
}
