// CREAZIONE GUIDATA — passo 4 LINGUE (mockup "crea-lingue", regola REG068): il Comune (sempre,
// già segnato) più due lingue standard a scelta, lette dalle voci visibili in Biblioteca (le
// rare non si scelgono qui). "Tira un d12" usa la tabella delle lingue standard (SRD 5.2.1 p. 20,
// data.roll di ogni lingua) con il tiro comune dell'app: segue Torre > Gameplay. Una lingua che
// si ha già si ritira (il Comune non è nella tabella: lo sanno tutti). In campagna è il DM a dire
// quali lingue servono. Tre colonne e riquadro a destra sul computer (30/12/2026); sul telefono due
// colonne e il tiro in una riga chiusa.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/dice/dice_type.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/cards/atlas_fold_row.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../rules/rules.dart';
import '../../../settings/presentation/widgets/gameplay/dice_roll_action.dart';
import '../../domain/creation_choice.dart';
import '../../domain/creation_languages.dart';
import '../../domain/creation_view.dart';
import '../creation_choice_section.dart';
import '../creation_detail_card.dart';
import '../creation_layout.dart';
import '../creation_names.dart';
import '../creation_panorama.dart';
import '../creation_widgets.dart';
import '../creation_theme.dart';

class LanguagesStep extends ConsumerStatefulWidget {
  const LanguagesStep({super.key, required this.view, required this.onChange});

  final CreationView view;
  final DraftChange onChange;

  @override
  ConsumerState<LanguagesStep> createState() => _LanguagesStepState();
}

class _LanguagesStepState extends ConsumerState<LanguagesStep> {
  /// Esito dell'ultimo tiro, in parole.
  String? _rolled;

  Future<void> _roll(CreationChoice choice) async {
    final l10n = context.l10n;
    final names = CreationNames.of(context, widget.view.catalog);
    final r = await rollDice(context, ref, DiceType.d12);
    if (r == null || !mounted) return;
    final view = widget.view;
    final id = rolledLanguage(view.catalog.ofType('language'), r.result.total);
    if (id == null) return;
    final free = choice.from.contains(id) && view.takenBy(choice, id) == null && !view.draft.languages.contains(id);
    setState(() => _rolled = free
        ? l10n.creationRolledLanguage(r.result.total, names.entry(id))
        : l10n.creationRolledAgain(r.result.total, names.entry(id)));
    if (free) widget.onChange((d) => d.languages.length < choice.count ? d.withPicks('languages', [...d.languages, id]) : d);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final view = widget.view;
    final names = CreationNames.of(context, view.catalog);
    final choice = view.choice('languages')!;
    final always = [for (final e in view.catalog.ofType('language')) if (isEveryCharacterLanguage(e.data)) e];
    final picks = view.draft.languages;
    final muted = AtlasText.body.copyWith(color: p.textSecondary);
    final phone = AtlasLayout.isPhone(context);
    final shown = view.catalog.byId[picks.firstOrNull] ?? always.firstOrNull;
    final title = picks.isEmpty ? null : Text(picks.map(names.entry).join(l10n.creationAnd), style: AtlasText.sectionTitle.copyWith(color: p.gold).withTitleFont(context));
    final dm = Text(l10n.creationLanguagesDm, style: muted.copyWith(height: 1.2));
    final roll = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(l10n.creationLanguagesRoll, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
      const SizedBox(height: AtlasSpacing.sm),
      OutlinedButton.icon(
        key: const Key('creation-language-roll'),
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget)),
        onPressed: picks.length >= choice.count ? null : () => _roll(choice),
        icon: const AtlasIcon(AtlasIcons.setDice),
        label: Text(l10n.creationLanguagesRollButton),
      ),
      if (_rolled != null)
        Padding(
          padding: const EdgeInsets.only(top: AtlasSpacing.sm),
          child: Semantics(liveRegion: true, child: Text(_rolled!, key: const Key('creation-language-rolled'), style: AtlasText.body.copyWith(color: p.textPrimary))),
        ),
    ]);
    final main = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      CreationSectionTitle(names.title(choice), count: picks.length, of: choice.count),
      CreationChoiceOptions(
        view: view,
        choice: choice,
        onChange: widget.onChange,
        columns: phone ? 2 : 3,
        fixed: [for (final e in always) CreationOption(e.id, l10n.creationLanguageAlways(e.displayName(names.lang)), fixed: true)],
      ),
    ]);
    return CreationTwoPanes(
      main: main,
      side: CreationCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (phone) ...[
            Row(children: [
              if (shown != null) ...[CreationRoundIcon(entry: shown), const SizedBox(width: AtlasSpacing.sm2)],
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [?title, dm])),
            ]),
            const SizedBox(height: AtlasSpacing.sm),
            AtlasFoldRow(key: const Key('creation-fold-roll'), title: l10n.creationLanguagesRollButton, preview: l10n.creationLanguagesRoll, child: roll),
          ] else ...[
            if (shown != null) ...[
              CreationPanorama(scene: CreationScene.study, emblem: (size) => CreationRoundIcon(entry: shown, size: size)),
              const SizedBox(height: AtlasSpacing.sm),
            ],
            if (title != null) ...[title, const SizedBox(height: AtlasSpacing.xs)],
            dm,
            const SizedBox(height: AtlasSpacing.sm),
            roll,
          ],
        ]),
      ),
    );
  }
}
