// CREAZIONE GUIDATA — passo 1 CLASSE (mockup "crea-classe"). Le classi sono quelle visibili
// in Biblioteca (anche private per chi è nel gruppo); il riquadro mostra i dati del compendio:
// caratteristica primaria, Dado Vita, le sottoclassi con il livello a cui si scelgono (si aprono
// nella loro carta), le abilità della classe e, in righe chiuse, le altre scelte del 1° livello
// (strumenti, privilegi, armi, trucchetti in più: creation_choices.dart). Sul telefono anche
// sottoclassi e abilità sono righe chiuse.
import 'package:flutter/material.dart';
import '../../../../compendium/domain/glossary.dart';
import '../../../../compendium/presentation/browse/entry_viewer.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/cards/atlas_fold_row.dart';
import '../../domain/creation_options.dart';
import '../../domain/creation_steps.dart';
import '../../domain/creation_view.dart';
import '../creation_choice_section.dart';
import '../creation_detail_card.dart';
import '../creation_layout.dart';
import '../creation_names.dart';
import '../creation_panorama.dart';
import '../creation_widgets.dart';

class ClassStep extends StatelessWidget {
  const ClassStep({super.key, required this.view, required this.onChange});

  final CreationView view;
  final DraftChange onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final names = CreationNames.of(context, view.catalog);
    final chosen = view.cls;
    final data = view.classData;
    Widget? detail;
    if (chosen != null) {
      final subs = subclassesOf(view.catalog.ofType('subclass'), chosen, names.lang);
      final primary = [for (final a in classPrimary(chosen)) names.entry(a)];
      final chips = CreationChips(
        keyPrefix: 'creation-subclass',
        options: [for (final s in subs) CreationOption(s.id, s.displayName(names.lang))],
        selected: const [],
        onChanged: (l) => openEntryViewer(context, subs, subs.indexWhere((s) => s.id == l.single)),
      );
      detail = CreationDetailCard(
        entry: chosen,
        scene: CreationScene.castle,
        sceneOnPhone: true,
        stars: {...primary},
        facts: [
          ...primary,
          if (data != null) l10n.creationHitDie(data.hitDie),
        ],
        children: [
          if (data != null && subs.isNotEmpty && AtlasLayout.isPhone(context))
            Padding(
              padding: const EdgeInsets.only(top: AtlasSpacing.sm),
              child: AtlasFoldRow(
                key: const Key('creation-fold-subclasses'),
                title: l10n.creationSubclasses(data.subclassLevel),
                preview: [for (final s in subs) s.displayName(names.lang)].join(', '),
                child: chips,
              ),
            )
          else if (data != null) ...[
            CreationSectionTitle(l10n.creationSubclasses(data.subclassLevel)),
            if (subs.isEmpty) Text(l10n.classNoSubclasses, style: AtlasText.body.copyWith(color: context.atlas.textMuted)),
            chips,
          ],
          for (final c in view.choicesOf(CreationStep.classe))
            if (c.id == 'classSkills')
              CreationChoiceSection(view: view, choice: c, onChange: onChange, help: GlossaryTerm.skill)
            else
              CreationChoiceFold(key: ValueKey(c.id), view: view, choice: c, onChange: onChange),
        ],
      );
    }
    return CreationTwoPanes(
      main: CreationPickGrid(
        keyPrefix: 'creation-class',
        entries: creationEntries(view.catalog.ofType('class'), 'class', names.lang),
        selected: {?chosen?.id},
        onPick: (e) => onChange((d) => d.withClass(e.id)),
      ),
      side: detail,
    );
  }
}
