// COMPENDIO — dati di comportamento degli incantesimi per "Tira dalla carta" (24/12/2026).
// Regola del proprietario: gli incantesimi restano approvati e visibili; i pulsanti di
// tiro compaiono per tutti (ospiti compresi) SOLO quando i dati sono approvati; prima,
// solo in modalità sviluppatore. Ospiti: solo dati SRD approvati (mai privati).
// Se i pulsanti non compaiono: controllare lo stato della voce SAZ in Revisione.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/settings/data/account_preferences_sync.dart';
import '../../features/settings/provider/dev_mode_provider.dart';
import '../../rules/incantesimi/spell_action.dart';
import '../domain/compendium_entry.dart';
import 'compendium_providers.dart';

/// Dati di un incantesimo, con la voce SAZ (stato e versione) da cui vengono.
class SpellActionView {
  const SpellActionView(this.entry, this.action);

  final CompendiumEntry entry;
  final SpellAction action;
}

/// Incantesimo (SPL/CAN) → dati di comportamento usabili da chi guarda.
final spellActionsProvider = Provider<Map<String, SpellActionView>>((ref) {
  final data = ref.watch(compendiumProvider).value;
  if (data == null) return const {};
  final guest = ref.watch(preferencesUidProvider) == null;
  final drafts = !guest && ref.watch(devModeProvider).enabled;
  final out = <String, SpellActionView>{};
  for (final e in guest ? data.guestVisible : data.byId.values) {
    if (e.type != spellActionType || !(e.isApproved || drafts)) continue;
    final a = SpellAction.fromData(e.data);
    if (a != null) out[a.spell] = SpellActionView(e, a);
  }
  return out;
});
