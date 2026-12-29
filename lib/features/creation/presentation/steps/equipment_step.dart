// CREAZIONE GUIDATA — passo 6 EQUIPAGGIAMENTO (mockup "crea-equipaggiamento"): i pacchetti
// della classe (REG070: A, B, a volte C) e del background (REG055: A o 50 mo), letti dai dati
// delle voci scelte. Sotto il pacchetto scelto, le voci "a scelta" (simbolo sacro, strumento…)
// con le opzioni prese dalle voci visibili. Gli oggetti senza scheda (es. il libro degli
// incantesimi) si mostrano con il loro nome. Niente inventario qui: arriva con il Riepilogo.
import 'package:flutter/material.dart';
import '../../../../compendium/domain/compendium_entry.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/cards/atlas_card.dart';
import '../../../../core/widgets/cards/atlas_choice_card.dart';
import '../../../../rules/rules.dart';
import '../../domain/creation_draft.dart';
import '../../domain/creation_equipment.dart';
import '../creation_widgets.dart';

class EquipmentStep extends StatelessWidget {
  const EquipmentStep({super.key, required this.draft, required this.visible, required this.onChange});

  final CreationDraft draft;
  final List<CompendiumEntry> visible;
  final ValueChanged<CreationDraft Function(CreationDraft)> onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final lang = Localizations.localeOf(context).languageCode;
    final byId = {for (final e in visible) e.id: e};
    final tools = equipmentTools(visible);
    final cls = byId[draft.classId];
    final bg = byId[draft.backgroundId];
    String name(String id) => byId[id]?.displayName(lang) ?? id;

    // Una voce del pacchetto come testo (quantità, nome, "uno a scelta").
    String line(Map it) {
      final count = (it['count'] as num? ?? 1).toInt();
      final String label;
      if (it['sameAsTool'] == true && it['choose'] == null) {
        label = draft.bgTool != null || bg == null ? name(draft.bgTool ?? '') : l10n.creationEquipmentSameTool;
      } else if (it['choose'] is List && (it['choose'] as List).every((c) => byId.containsKey(c))) {
        label = (it['choose'] as List).map((c) => name('$c')).join(l10n.compSpeciesOr);
      } else if (it['choose'] != null) {
        label = l10n.creationEquipmentPickOne;
      } else if (it['name'] is Map) {
        label = '${(it['name'] as Map)[lang] ?? (it['name'] as Map)['en'] ?? ''}';
      } else {
        label = name('${it['id']}');
      }
      return count > 1 ? l10n.compPackItem(count, label) : label;
    }

    String describe(CompendiumEntry e, String option, int gp) {
      final o = ((e.data['equipment'] as Map?) ?? const {})[option] as Map?;
      return [
        for (final it in ((o?['items'] as List?) ?? const []).whereType<Map>()) line(it),
        if (gp > 0) l10n.creationEquipmentGp(gp),
      ].join(', ');
    }

    // Un gruppo di pacchetti (classe o background) con le voci a scelta sotto quello scelto.
    List<Widget> group({
      required String keyPrefix,
      required String title,
      required CompendiumEntry e,
      required List<String> options,
      required int Function(String) gp,
      required List<List<String>> Function(String) choices,
      required String? selected,
      required List<String> picks,
      required CreationDraft Function(CreationDraft, String, List<String>) set,
    }) =>
        [
          CreationSectionTitle(title),
          for (final o in options) ...[
            AtlasChoiceCard(
              key: Key('$keyPrefix-$o'),
              title: l10n.creationEquipmentOption(o.toUpperCase()),
              description: describe(e, o, gp(o)),
              selected: o == selected,
              onTap: () => onChange((d) => set(d, o, const [])),
            ),
            const SizedBox(height: AtlasSpacing.sm),
          ],
          if (selected != null)
            for (final (i, c) in choices(selected).indexed) ...[
              CreationSectionTitle(l10n.creationEquipmentChoose(selected.toUpperCase())),
              CreationChips(
                keyPrefix: '$keyPrefix-pick-$i',
                options: [for (final id in c) (id, name(id))],
                selected: [if (i < picks.length && picks[i].isNotEmpty) picks[i]],
                onChanged: (l) => onChange((d) => set(d, selected, setEquipmentPick(picks, i, l.firstOrNull ?? ''))),
              ),
            ],
          const SizedBox(height: AtlasSpacing.md),
        ];

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (cls != null)
        ...group(
          keyPrefix: 'creation-class-eq',
          title: '${l10n.creationEquipmentClass} · ${cls.displayName(lang)}',
          e: cls,
          options: classEquipmentOptions(cls.data),
          gp: (o) => classEquipmentGp(cls.data, o),
          choices: (o) => classEquipmentChoices(cls.data, o, tools),
          selected: draft.classEquipment,
          picks: draft.classPicks,
          set: (d, o, picks) => d.withClassEquipment(o, picks),
        ),
      if (bg != null)
        ...group(
          keyPrefix: 'creation-bg-eq',
          title: '${l10n.creationEquipmentBackground} · ${bg.displayName(lang)}',
          e: bg,
          options: backgroundEquipmentOptions(bg),
          gp: (o) => backgroundEquipmentGp(bg, o),
          choices: (o) => backgroundEquipmentChoices(bg, o),
          selected: draft.bgEquipment,
          picks: draft.bgPicks,
          set: (d, o, picks) => d.withBgEquipment(o, picks),
        ),
      if (cls == null || bg == null)
        Text(l10n.creationNeedsStep(l10n.creationStepName(cls == null ? 'classe' : 'background')), style: AtlasText.body.copyWith(color: p.textSecondary)),
      AtlasCard(child: Text(l10n.creationEquipmentNote, style: AtlasText.body.copyWith(color: p.textSecondary))),
    ]);
  }
}
