// SCHEDA, STATO DI GIOCO — le condizioni (disegni "condizioni" e "scheda-battaglia", 31/12/2026): il
// riquadro con concentrazione, condizioni attive e "Aggiungi condizione", e il pop-up con le 14
// condizioni, la durata scritta a mano e la loro regola. L'Indebolimento ha i livelli (0–6).
// Gli effetti sui tiri: domain/state/state_effects.dart. Quando finiscono lo decide il tavolo.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../compendium/presentation/browse/entry_viewer.dart';
import '../../../../../compendium/presentation/entry_icon.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../rules/rules.dart';
import '../../../../creation/domain/creation_catalog.dart';
import '../../../domain/character.dart';
import '../../../domain/state/state_actions.dart';
import '../../../providers/sheet_providers.dart';
import '../overview/checks_section.dart' show sheetButton;
import '../sheet_card.dart';
import '../sheet_frame.dart';
import 'concentration.dart';
import 'condition_popup.dart';
import 'count_popup.dart';
import 'play_change.dart';

String conditionName(CreationCatalog catalog, String code, String lang) => catalog.byId[code]?.displayName(lang) ?? code;

class ConditionsCard extends ConsumerWidget {
  const ConditionsCard({super.key, required this.character, required this.editable, required this.canAdd});

  final Character character;
  final bool editable;

  /// "Aggiungi condizione": in Battaglia sempre; in Esplora il riquadro c'è solo se c'è qualcosa.
  final bool canAdd;

  static bool any(Character c) => c.play.state.conditions.isNotEmpty || c.play.state.exhaustion > 0 || c.play.state.concentration.isNotEmpty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n, p = context.atlas, s = character.play.state, id = character.id;
    final lang = Localizations.localeOf(context).languageCode, catalog = ref.watch(sheetCatalogProvider);

    Widget row(String code, String title, String detail, Widget? end) {
      final e = catalog.byId[code];
      return Row(key: Key('play-condition-$code'), children: [
        Expanded(
          child: InkWell(
            onTap: e == null ? null : () => openEntryViewer(context, [e], 0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
              child: Row(children: [
                if (e != null) EntryIcon(entry: e, size: 32),
                const SizedBox(width: AtlasSpacing.sm2),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold, height: 1.2)),
                    if (detail.isNotEmpty) Text(detail, style: AtlasText.subtitle.copyWith(color: p.textSecondary, height: 1.2)),
                  ]),
                ),
              ]),
            ),
          ),
        ),
        if (editable) ?end,
      ]);
    }

    Future<void> exhaustion() async {
      final n = await showCountPopup(context, title: conditionName(catalog, Condition.exhaustion.code, lang), value: s.exhaustion, max: 6, message: l10n.playExhaustionAsk);
      if (n != null) playChange(ref, id, conditionName(catalog, Condition.exhaustion.code, lang), (c, _) => setExhaustion(c, n));
    }

    final rows = [
      if (s.concentration.isNotEmpty) ConcentrationLine(characterId: id, spell: s.concentration, editable: editable),
      if (s.exhaustion > 0)
        row(Condition.exhaustion.code, l10n.playExhaustion(s.exhaustion), l10n.playExhaustionEffect(2 * s.exhaustion),
            OutlinedButton(key: const Key('play-exhaustion-edit'), onPressed: exhaustion, child: Text(l10n.playChangeLevel))),
      for (final MapEntry(key: code, value: duration) in s.conditions.entries)
        row(code, conditionName(catalog, code, lang), duration,
            OutlinedButton(
              key: Key('play-condition-end-$code'),
              onPressed: () => playChange(ref, id, conditionName(catalog, code, lang), (c, _) => removeCondition(c, code)),
              child: Text(l10n.playEnd),
            )),
    ];
    final add = !(editable && canAdd)
        ? null
        : sheetButton(context, key: const Key('play-condition-add'), text: l10n.playConditionAdd, icon: const Icon(Icons.add), onPressed: () async {
            final pick = await showConditionPopup(context, catalog, active: s.conditions, exhausted: s.exhaustion > 0);
            if (pick == null) return;
            if (pick.code == Condition.exhaustion.code) return exhaustion();
            playChange(ref, id, conditionName(catalog, pick.code, lang), (c, _) => addCondition(c, pick.code, duration: pick.duration));
          });
    // Sul telefono, come nel disegno: un riquadro per riga, senza titolo.
    if (!SheetFrame.isWide(context)) {
      return Column(key: const Key('play-conditions'), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final (i, w) in [for (final r in rows) SheetCard(child: r), ?add].indexed) ...[if (i > 0) const SizedBox(height: AtlasSpacing.sm), w],
      ]);
    }
    return SheetCard(
      key: const Key('play-conditions'),
      title: l10n.playConditionsTitle,
      icon: const Icon(Icons.warning_amber_outlined),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final (i, w) in rows.indexed) ...[if (i > 0) const SizedBox(height: AtlasSpacing.sm), w],
        if (rows.isEmpty) Text(l10n.playConditionsNone, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
        if (add != null) ...[const SizedBox(height: AtlasSpacing.sm), add],
      ]),
    );
  }
}
