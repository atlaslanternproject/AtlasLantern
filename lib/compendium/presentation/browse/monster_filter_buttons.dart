// COMPENDIO — filtri dei MOSTRI nella barra a icone (29/12/2026, Parte 4): Grado di sfida, Taglia,
// Tipo, Movimento (volo, nuoto…), Forma selvatica ("Druido di 2º/4º/8º livello": le creature che
// può assumere) e Famiglio (forme di Trova famiglio). Stesso pulsante e stesso pop-up degli altri
// filtri (entry_filters_bar.dart, entry_filter_popup.dart); valori presi dai dati presenti.
// Lettura dei dati: compendium/domain/monster.dart.
import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../../domain/compendium_entry.dart';
import '../../domain/entry_filters.dart';
import '../../domain/monster.dart';
import 'entry_filter_popup.dart';
import 'item_filter_buttons.dart' show FilterButton;

List<Widget> monsterFilterButtons(
  BuildContext context,
  AppLocalizations l10n,
  List<CompendiumEntry> all,
  EntryFilters f,
  ValueChanged<EntryFilters> onChanged,
  FilterButton button,
) {
  final monsters = all.where((e) => e.type == monsterType).toList();
  if (monsters.isEmpty) return const [];
  final m = f.monster;
  final crs = ({for (final e in monsters) '${e.data['gs']}'}.toList()
    ..sort((a, b) => (monsterCr(monsters.firstWhere((e) => '${e.data['gs']}' == a)) ?? 0)
        .compareTo(monsterCr(monsters.firstWhere((e) => '${e.data['gs']}' == b)) ?? 0)));
  List<String> present(List<String> order, Iterable<String?> Function(CompendiumEntry) of) {
    final have = {for (final e in monsters) ...of(e)};
    return order.where(have.contains).toList();
  }

  final sizes = present(monsterSizes, (e) => [monsterSize(e)]);
  final kinds = present(monsterTypes, (e) => [monsterKind(e)]);
  final moves = present(monsterMoves, monsterMovesOf);
  String yesNo(bool v) => v ? l10n.compYes : l10n.compNo;
  Widget pick<T extends Object>(String key, IconData icon, String title, List<T> values, T? current,
          String Function(T) name, MonsterFilters Function(T?) set) =>
      button(
        Key('filter-monster-$key'),
        icon,
        current == null ? title : (current is bool ? '$title: ${name(current)}' : name(current)),
        current != null,
        () => pickFilter<T>(context, title, values, current, name, (v) => onChanged(f.copyWith(monster: set(v)))),
      );
  return [
    pick<String>('cr', Icons.trending_up, l10n.monsterCr, crs, m.cr, (v) => v, (v) => m.copyWith(cr: () => v)),
    if (sizes.length > 1)
      pick<String>('size', Icons.straighten, l10n.monsterFilterSize, sizes, m.size, l10n.monsterSizeName,
          (v) => m.copyWith(size: () => v)),
    if (kinds.length > 1)
      pick<String>('kind', Icons.pets_outlined, l10n.monsterFilterKind, kinds, m.kind, l10n.monsterKindName,
          (v) => m.copyWith(kind: () => v)),
    if (moves.isNotEmpty)
      pick<String>('move', Icons.air, l10n.monsterFilterMove, moves, m.move, l10n.monsterMoveName,
          (v) => m.copyWith(move: () => v)),
    pick<int>('wildshape', Icons.nature_people_outlined, l10n.monsterFilterWildShape, wildShapeLevels, m.wildShapeLevel,
        l10n.monsterWildShapeAt, (v) => m.copyWith(wildShapeLevel: () => v)),
    pick<bool>('familiar', Icons.flutter_dash, l10n.monsterFilterFamiliar, const [true, false], m.familiar, yesNo,
        (v) => m.copyWith(familiar: () => v)),
  ];
}
