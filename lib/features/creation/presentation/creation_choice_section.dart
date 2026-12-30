// CREAZIONE — UNA scelta a schermo, uguale in ogni passo e nella Scheda veloce (30/12/2026):
// - [CreationChoiceSection]: titolo con il conto e le voci (le scelte di sempre: abilità, taglia…);
// - [CreationChoiceFold]: la stessa scelta in una riga chiusa (privilegi, talenti, strumenti),
//   con il segno di completo e, da chiusa, ciò che si è scelto.
// Trucchetti e incantesimi usano il selettore con ricerca (creation_spell_picker.dart).
// Il testo del privilegio e dell'opzione scelta è quello SRD della classe (class_text.dart).
import 'package:flutter/material.dart';
import '../../../compendium/domain/class_text.dart';
import '../../../compendium/presentation/browse/entry_viewer.dart';
import '../../../compendium/presentation/entry_text.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/cards/atlas_fold_row.dart';
import '../domain/creation_choice.dart';
import '../domain/creation_draft.dart';
import '../domain/creation_view.dart';
import 'creation_names.dart';
import 'creation_spell_picker.dart';
import 'creation_widgets.dart';

typedef DraftChange = void Function(CreationDraft Function(CreationDraft d) change);

/// Chiavi delle voci delle scelte storiche; le altre: 'creation-pick-' e il nome.
String creationKeyPrefix(String id) => switch (id) {
      'classSkills' => 'creation-skill',
      'bgTool' => 'creation-tool',
      'speciesSize' => 'creation-size',
      'speciesOption' => 'creation-option',
      'speciesSpellAbility' => 'creation-spell-ability',
      'speciesSkill' => 'creation-species-skill',
      'languages' => 'creation-language',
      'cantrips' => 'creation-cantrip',
      'book' => 'creation-book',
      'prepared' => 'creation-prepared',
      _ => 'creation-pick-$id',
    };

/// Avviso quando in Biblioteca non ci sono abbastanza voci: decide il DM.
class CreationShortNotice extends StatelessWidget {
  const CreationShortNotice({super.key, required this.view, required this.choice});

  final CreationView view;
  final CreationChoice choice;

  @override
  Widget build(BuildContext context) => !view.short(choice)
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(bottom: AtlasSpacing.xs),
          child: Text(
            context.l10n.creationSpellsShort(view.freeOf(choice).length, choice.count),
            key: Key('${creationKeyPrefix(choice.id)}-short'),
            style: AtlasText.body.copyWith(color: context.atlas.error),
          ),
        );
}

/// Le voci di una scelta (senza titolo).
class CreationChoiceOptions extends StatelessWidget {
  const CreationChoiceOptions({super.key, required this.view, required this.choice, required this.onChange, this.columns, this.fixed = const []});

  final CreationView view;
  final CreationChoice choice;
  final DraftChange onChange;
  final int? columns;

  /// Voci che si hanno sempre, mostrate per prime nella stessa griglia (il Comune).
  final List<CreationOption> fixed;

  @override
  Widget build(BuildContext context) {
    final names = CreationNames.of(context, view.catalog);
    if (choice.kind == ChoiceKind.cantrip || choice.kind == ChoiceKind.spell) {
      return CreationSpellPicker(view: view, choice: choice, onChange: onChange);
    }
    final picks = view.draft.picks(choice.id);
    String? note(String code) {
      final g = view.takenBy(choice, code);
      if (g != null) return names.from(g);
      // Armi: la proprietà di maestria che si potrà usare.
      final mastery = choice.kind == ChoiceKind.weapon ? view.catalog.byId[code]?.data['mastery'] : null;
      return mastery is String ? names.entry(mastery) : null;
    }

    final options = [
      for (final code in choice.from) CreationOption(code, names.option(choice, code), note: note(code), enabled: view.takenBy(choice, code) == null),
    ];
    if (choice.kind != ChoiceKind.option && choice.kind != ChoiceKind.ability) options.sort((a, b) => a.label.compareTo(b.label));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      CreationShortNotice(view: view, choice: choice),
      CreationChips(
        keyPrefix: creationKeyPrefix(choice.id),
        options: [...fixed, ...options],
        selected: picks,
        max: choice.count,
        columns: columns,
        onChanged: (l) => onChange((d) => d.withPicks(choice.id, l)),
      ),
      if (choice.kind == ChoiceKind.feat)
        for (final f in picks)
          if (view.catalog.byId[f] case final feat?)
            Padding(
              padding: const EdgeInsets.only(top: AtlasSpacing.sm),
              child: OutlinedButton.icon(
                key: Key('creation-more-$f'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget)),
                onPressed: () => openEntryViewer(context, [feat], 0),
                icon: const Icon(Icons.visibility_outlined),
                label: Text(context.l10n.creationMoreAbout(names.entry(f))),
              ),
            ),
    ]);
  }
}

class CreationChoiceSection extends StatelessWidget {
  const CreationChoiceSection({super.key, required this.view, required this.choice, required this.onChange, this.help, this.columns});

  final CreationView view;
  final CreationChoice choice;
  final DraftChange onChange;
  final String? help;
  final int? columns;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        CreationSectionTitle(
          CreationNames.of(context, view.catalog).title(choice),
          count: choice.count > 1 ? view.draft.picks(choice.id).length : null,
          of: choice.count,
          help: help,
        ),
        CreationChoiceOptions(view: view, choice: choice, onChange: onChange, columns: columns),
      ]);
}

class CreationChoiceFold extends StatelessWidget {
  const CreationChoiceFold({super.key, required this.view, required this.choice, required this.onChange});

  final CreationView view;
  final CreationChoice choice;
  final DraftChange onChange;

  /// Testi SRD del privilegio e dell'opzione scelta (solo per le scelte di classe con opzioni).
  List<String> _texts(String lang) {
    final text = view.cls?.textIn(lang);
    if (choice.kind != ChoiceKind.option || text == null || !choice.id.startsWith('class.')) return const [];
    final parts = splitClassText(text);
    String? body(List<TextSection> l, String? title) => l.where((s) => s.title == title).firstOrNull?.bodyOf(text);
    return [
      ?body(parts.features, choice.title[lang]),
      for (final x in view.draft.picks(choice.id)) ?body(parts.options, choice.optionNames[x]?[lang]),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final names = CreationNames.of(context, view.catalog);
    final picks = view.draft.picks(choice.id);
    final done = view.choiceDone(choice);
    final texts = _texts(names.lang);
    return Padding(
      padding: const EdgeInsets.only(top: AtlasSpacing.sm),
      child: AtlasFoldRow(
        key: Key('creation-fold-${choice.id}'),
        leading: Icon(done ? Icons.check_circle_outline : Icons.radio_button_unchecked, color: done ? p.success : p.gold),
        title: names.title(choice),
        preview: [
          context.l10n.creationCount(picks.length, view.needed(choice)),
          if (picks.isNotEmpty) [for (final x in picks) names.option(choice, x)].join(', '),
        ].join(' · '),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (texts.isNotEmpty) ...[EntryText(texts.first), const SizedBox(height: AtlasSpacing.sm)],
          Align(alignment: AlignmentDirectional.centerEnd, child: CreationCount(count: picks.length, of: choice.count)),
          const SizedBox(height: AtlasSpacing.sm),
          CreationChoiceOptions(view: view, choice: choice, onChange: onChange),
          for (final t in texts.skip(1)) Padding(padding: const EdgeInsets.only(top: AtlasSpacing.sm), child: EntryText(t)),
        ]),
      ),
    );
  }
}
