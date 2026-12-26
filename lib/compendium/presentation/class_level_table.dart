// COMPENDIO — tabella dei livelli 1–20 di una CLASSE (24/12/2026), disegnata con il
// componente comune AtlasTable (scorrimento con prima colonna ferma o riquadri sul telefono).
// Colonne: Livello, Bonus di competenza (REG003), Privilegi di classe (REG066), colonne della
// classe (Ire, Dado bardico…), poi per gli incantatori Trucchetti, Incantesimi preparati e
// slot per livello (REG067) oppure, per il Warlock, Slot incantesimo e Livello degli slot.
// I numeri vengono dalle regole, i nomi dalle tabelle SRD nei dati della voce.
// "—" = nessun valore. Distanze (unit "feet") nelle unità scelte nelle impostazioni.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/l10n_extension.dart';
import '../../core/theme/atlas_palette.dart';
import '../../core/theme/atlas_spacing.dart';
import '../../core/theme/atlas_typography.dart';
import '../../core/widgets/cards/atlas_card.dart';
import '../../core/widgets/tables/atlas_table.dart';
import '../../features/settings/provider/regional_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../rules/rules.dart';

const String _none = '—';

/// Intestazione e righe della tabella (logica pura, provata nei test).
(List<String>, List<List<String>>) classTableRows(AppLocalizations l10n, ClassData c, String lang, AtlasFormats formats) {
  final sc = c.spellcasting;
  final pact = sc?.kind == CasterKind.pact;
  final maxSlot = sc == null || pact ? 0 : sc.slots!.map((r) => r.length).fold(0, (a, b) => b > a ? b : a);
  String cell(Object? v, String? unit) => switch (v) {
        null => _none,
        // Colonna in piedi (Movimento senza armatura del Monaco): è un aumento, "+3 m" / "+10 ft".
        final num n when unit == 'feet' => '+${formats.length(n.toDouble())}',
        final v => '$v',
      };
  String count(int n) => n == 0 ? _none : '$n';
  final header = [
    l10n.compClassLevel,
    l10n.compClassPb,
    l10n.compClassFeatures,
    for (final col in c.columns) col.name[lang] ?? col.name['en'] ?? col.code,
    if (sc?.cantrips != null) l10n.compClassCantrips,
    if (sc != null) l10n.compClassPrepared,
    for (var s = 1; s <= maxSlot; s++) l10n.compClassSlot(s),
    if (pact) l10n.compClassPactSlots,
    if (pact) l10n.compClassSlotLevel,
  ];
  final rows = [
    for (var level = 1; level <= 20; level++)
      () {
        final slots = spellSlotsAt(c, level);
        final feats = classFeaturesAt(c, level).map((f) => f.name[lang] ?? f.name['en'] ?? f.code).join(', ');
        return [
          '$level',
          '+${proficiencyBonus(level)}',
          feats.isEmpty ? _none : feats,
          for (final col in c.columns) cell(classColumnAt(c, col.code, level), col.unit),
          if (sc?.cantrips != null) count(cantripsKnown(c, level)),
          if (sc != null) count(preparedSpells(c, level)),
          for (var s = 1; s <= maxSlot; s++) count(slots[s - 1]),
          if (pact) count(slots.fold(0, (a, b) => a + b)),
          if (pact) count(pactSlotLevel(c, level)),
        ];
      }(),
  ];
  return (header, rows);
}

class ClassLevelTable extends ConsumerWidget {
  const ClassLevelTable({super.key, required this.data});

  final Map<String, Object?> data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ClassData.fromData(data);
    if (c == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final (header, rows) = classTableRows(l10n, c, lang, ref.watch(atlasFormatsProvider));
    return Padding(
      padding: const EdgeInsets.only(top: AtlasSpacing.md),
      child: AtlasCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l10n.compClassTable, style: AtlasText.body.copyWith(color: context.atlas.textPrimary, fontWeight: FontWeight.bold)),
          const SizedBox(height: AtlasSpacing.sm),
          AtlasTable(header: header, rows: rows),
        ]),
      ),
    );
  }
}
