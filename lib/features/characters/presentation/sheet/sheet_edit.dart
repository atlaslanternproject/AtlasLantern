// PERSONAGGI — applicare un'azione della scheda (F5.3, 22/12/2026): calcola il personaggio
// nuovo con una funzione del dominio (inventory_actions.dart, purse_actions.dart…) e lo
// salva senza aspettare. Le richieste impossibili (StateError del dominio, es. togliere
// monete che non ci sono) non salvano niente e restituiscono null: l'interfaccia non
// dovrebbe proporle, questo è solo un paracadute. Restituisce il personaggio dopo
// l'azione, per "Annulla". editCharacterBase (30/12/2026): "Modifica personaggio" del menu, con il
// pop-up comune (ritratto, nome, punteggi, taglia). Il ritratto si salva da solo.
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/character.dart';
import '../../providers/character_actions.dart';
import '../character_form_popup.dart';
import '../level_up/level_undo_section.dart';
import '../portrait/portrait_editor.dart';

Character? applyCharacterChange(WidgetRef ref, Character c, Character Function(Character) change) {
  final Character after;
  try {
    after = change(c);
  } on StateError {
    return null;
  }
  ref.read(characterActionsProvider).update(c, after);
  return after;
}

Future<void> editCharacterBase(BuildContext context, WidgetRef ref, Character c) async {
  final base = await showCharacterForm(context, initial: c.base, portrait: PortraitEditor(character: c), extra: LevelUndoSection(characterId: c.id));
  if (base != null) applyCharacterChange(ref, c, (c) => c.copyWith(base: base));
}
