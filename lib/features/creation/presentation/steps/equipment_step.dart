// CREAZIONE GUIDATA — passo 6 EQUIPAGGIAMENTO (mockup "crea-borsa"): i pacchetti della classe
// (REG070: A, B, per il Guerriero anche C) e del background (REG055: A o 50 mo), letti dai dati
// delle voci scelte. Riquadri grandi (Pacchetto, Monete d'oro) e sotto il contenuto di quello
// scelto, voce per voce, con le voci "a scelta" (simbolo sacro, strumento…) prese da quelle
// visibili. Gli oggetti finiscono nell'inventario con il Riepilogo (creation_inventory.dart).
import 'package:flutter/material.dart';
import '../../../../compendium/domain/compendium_entry.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../rules/rules.dart';
import '../../domain/creation_draft.dart';
import '../../domain/creation_equipment.dart';
import '../../domain/creation_view.dart';
import '../creation_choice_section.dart';
import '../creation_equipment_group.dart';
import '../creation_names.dart';
import '../creation_notice.dart';

class EquipmentStep extends StatelessWidget {
  const EquipmentStep({super.key, required this.view, required this.onChange});

  final CreationView view;
  final DraftChange onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final names = CreationNames.of(context, view.catalog);
    final draft = view.draft;
    final cls = view.cls, bg = view.background;

    CreationEquipmentGroup group(String prefix, String title, CompendiumEntry e, List<String> options, int Function(String) gp, String? selected,
            List<EquipmentPick> picks, String? tool, CreationDraft Function(CreationDraft, String, List<String>) set, List<String> now) =>
        CreationEquipmentGroup(
          names: names,
          keyPrefix: prefix,
          title: '$title · ${e.displayName(names.lang)}',
          options: [
            for (final o in options)
              EquipmentPack(
                code: o,
                gp: gp(o),
                lines: equipmentLines(((e.data['equipment'] as Map?) ?? const {})[o] as Map?, names, tool),
              ),
          ],
          selected: selected,
          picks: picks,
          onOption: (o) => onChange((d) => set(d, o, const [])),
          onPick: (i, id) => onChange((d) => set(d, selected!, setEquipmentPick(now, i, id))),
        );

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (cls == null || bg == null)
        CreationNotice(title: l10n.creationNeedsStep(l10n.creationStepName(cls == null ? 'classe' : 'background'))),
      if (cls != null)
        group(
          'creation-class-eq', l10n.creationEquipmentClass, cls,
          classEquipmentOptions(cls.data),
          (o) => classEquipmentGp(cls.data, o),
          draft.classEquipment,
          draft.classEquipment == null
              ? const []
              : [
                  for (final (i, c) in classEquipmentChoices(cls.data, draft.classEquipment!, view.catalog.tools).indexed)
                    EquipmentPick(i, c, i < draft.classPicks.length ? draft.classPicks[i] : '',
                        fixed: classPicksFromTool(cls, draft.classEquipment!).elementAtOrNull(i) ?? false),
                ],
          draft.picks('class.${choiceKey('tools', 1)}').firstOrNull,
          (d, o, l) => d.withClassEquipment(o, l),
          draft.classPicks,
        ),
      if (bg != null)
        group(
          'creation-bg-eq', l10n.creationEquipmentBackground, bg,
          backgroundEquipmentOptions(bg),
          (o) => backgroundEquipmentGp(bg, o),
          draft.bgEquipment,
          draft.bgEquipment == null
              ? const []
              : [
                  for (final (i, c) in backgroundEquipmentChoices(bg, draft.bgEquipment!).indexed)
                    EquipmentPick(i, c, i < draft.bgPicks.length ? draft.bgPicks[i] : ''),
                ],
          draft.bgTool,
          (d, o, l) => d.withBgEquipment(o, l),
          draft.bgPicks,
        ),
      const SizedBox(height: AtlasSpacing.md),
      Text(l10n.creationEquipmentNote, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
    ]);
  }
}
