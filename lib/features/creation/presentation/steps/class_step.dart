// CREAZIONE GUIDATA — passo 1 CLASSE (mockup "crea-classe"). Le classi sono quelle visibili
// in Biblioteca (anche private per chi è nel gruppo); il riquadro mostra i dati del compendio:
// caratteristica primaria, Dado Vita, le sottoclassi con il livello a cui si scelgono (si aprono
// nella loro carta) e la scelta delle abilità della classe (quante e quali, dai dati).
// Telefono: griglia e sotto il riquadro; computer: il riquadro a destra (CreationTwoPanes).
import 'package:flutter/material.dart';
import '../../../../compendium/domain/compendium_entry.dart';
import '../../../../compendium/presentation/browse/entry_viewer.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../rules/rules.dart';
import '../../domain/creation_draft.dart';
import '../../domain/creation_options.dart';
import '../creation_detail_card.dart';
import '../creation_layout.dart';
import '../../../../compendium/domain/glossary.dart';
import '../creation_widgets.dart';

class ClassStep extends StatelessWidget {
  const ClassStep({super.key, required this.draft, required this.visible, required this.onChange});

  final CreationDraft draft;
  final List<CompendiumEntry> visible;
  final ValueChanged<CreationDraft Function(CreationDraft)> onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    String name(String id) => visible.where((e) => e.id == id).firstOrNull?.displayName(lang) ?? id;
    final classes = creationEntries(visible, 'class', lang);
    final chosen = classes.where((e) => e.id == draft.classId).firstOrNull;
    Widget? detail;
    if (chosen != null) {
      final data = ClassData.fromData(chosen.data);
      final skills = classSkillChoice(chosen, visible);
      final subs = subclassesOf(visible, chosen, lang);
      detail = CreationDetailCard(
        entry: chosen,
        facts: [
          for (final a in classPrimary(chosen)) l10n.creationPrimary(name(a)),
          if (data != null) l10n.creationHitDie(data.hitDie),
        ],
        children: [
          if (data != null) ...[
            CreationSectionTitle(l10n.creationSubclasses(data.subclassLevel)),
            if (subs.isEmpty) Text(l10n.classNoSubclasses, style: AtlasText.body.copyWith(color: context.atlas.textMuted)),
            Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.xs, children: [
              for (var i = 0; i < subs.length; i++)
                ActionChip(
                  key: Key('creation-subclass-${subs[i].id}'),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  label: Text(subs[i].displayName(lang)),
                  onPressed: () => openEntryViewer(context, subs, i),
                ),
            ]),
          ],
          if (skills.count > 0) ...[
            CreationSectionTitle(l10n.creationClassSkills, count: draft.classSkills.length, of: skills.count, help: GlossaryTerm.skill),
            CreationChips(
              keyPrefix: 'creation-skill',
              options: [for (final s in skills.from) (s, name(s))],
              selected: draft.classSkills,
              max: skills.count,
              onChanged: (l) => onChange((d) => d.withClassSkills(l)),
            ),
          ],
        ],
      );
    }
    return CreationTwoPanes(
      main: CreationPickGrid(
        keyPrefix: 'creation-class',
        entries: classes,
        selected: {?draft.classId},
        onPick: (e) => onChange((d) => d.withClass(e.id)),
      ),
      side: detail,
    );
  }
}
