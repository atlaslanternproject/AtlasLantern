// COMPENDIO — pulsanti "Tipo di danno" e "Tiro salvezza" nella barra dei filtri degli incantesimi
// (29/12/2026, Parte 8). Stesso pulsante e stesso pop-up degli altri filtri; valori presi dai dati
// di tiro visibili (spell_action_providers.dart). Dominio: domain/spell_roll_filters.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../l10n/app_localizations.dart';
import '../../domain/compendium_entry.dart';
import '../../domain/entry_filters.dart';
import '../../providers/spell_action_providers.dart';
import '../spell/spell_roll_result.dart' show codeName;
import 'entry_filter_popup.dart';
import 'item_filter_buttons.dart' show FilterButton;

List<Widget> spellRollFilterButtons(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
  List<CompendiumEntry> all,
  EntryFilters f,
  ValueChanged<EntryFilters> onChanged,
  FilterButton button,
) {
  if (!all.any((e) => e.type == 'spell')) return const [];
  final lang = Localizations.localeOf(context).languageCode;
  final actions = {for (final MapEntry(:key, :value) in ref.watch(spellActionsProvider).entries) key: value.action};
  final damages = ({for (final a in actions.values) ...damagesOf(a)}.toList()..sort());
  final saves = ({for (final a in actions.values) if (a.save != null) a.save!.code}.toList()..sort());
  final s = f.spellRoll;
  String name(String code) => codeName(ref, code, lang);
  return [
    if (damages.isNotEmpty)
      button(
        const Key('filter-damage'),
        Icons.local_fire_department_outlined,
        s.damage == null ? l10n.compFilterDamage : name(s.damage!),
        s.damage != null,
        () => pickFilter<String>(context, l10n.compFilterDamage, damages, s.damage, name,
            (v) => onChanged(f.copyWith(spellRoll: SpellRollFilters.of(actions, damage: v, save: s.save)))),
      ),
    if (saves.isNotEmpty)
      button(
        const Key('filter-save'),
        Icons.shield_outlined,
        s.save == null ? l10n.compFilterSave : name(s.save!),
        s.save != null,
        () => pickFilter<String>(context, l10n.compFilterSave, saves, s.save, name,
            (v) => onChanged(f.copyWith(spellRoll: SpellRollFilters.of(actions, damage: s.damage, save: v)))),
      ),
  ];
}
