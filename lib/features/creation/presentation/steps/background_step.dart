// CREAZIONE GUIDATA — passo 2 BACKGROUND (mockup "crea-background"). I background sono quelli
// visibili in Biblioteca (SRD: 4; gli altri arrivano dal pacchetto del gruppo). Ogni riga dice
// quali caratteristiche aumenta e quale talento dà (dai dati della voce). Nel riquadro:
// abilità, talento e strumento del background, lo strumento a scelta se c'è, e come si
// aumentano i punteggi: "+2 e +1" oppure "+1, +1, +1" sulle sue tre caratteristiche (REG054).
// Le scelte interne del talento (es. gli incantesimi di Iniziato alla magia) arrivano dopo.
import 'package:flutter/material.dart';
import '../../../../compendium/domain/compendium_entry.dart';
import '../../../../compendium/presentation/entry_icon.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/cards/atlas_choice_card.dart';
import '../../domain/creation_draft.dart';
import '../../domain/creation_options.dart';
import '../creation_detail_card.dart';
import '../creation_layout.dart';
import '../creation_widgets.dart';

class BackgroundStep extends StatefulWidget {
  const BackgroundStep({super.key, required this.draft, required this.visible, required this.onChange});

  final CreationDraft draft;
  final List<CompendiumEntry> visible;
  final ValueChanged<CreationDraft Function(CreationDraft)> onChange;

  @override
  State<BackgroundStep> createState() => _BackgroundStepState();
}

class _BackgroundStepState extends State<BackgroundStep> {
  /// "two" = +2 e +1, "three" = +1 a tutte e tre (ricordato anche prima di scegliere le due).
  late String? _mode = _modeOf(widget.draft.bgIncrease);

  static String? _modeOf(Map<String, int> inc) => inc.isEmpty ? null : (inc.values.contains(2) || inc.length < 3 ? 'two' : 'three');

  @override
  void didUpdateWidget(BackgroundStep old) {
    super.didUpdateWidget(old);
    if (old.draft.backgroundId != widget.draft.backgroundId) _mode = null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final draft = widget.draft;
    final visible = widget.visible;
    final change = widget.onChange;
    final lang = Localizations.localeOf(context).languageCode;
    String name(String id) => visible.where((e) => e.id == id).firstOrNull?.displayName(lang) ?? id;
    String abbr(String id) => l10n.ruleAbilityAbbr(id);
    final backgrounds = creationEntries(visible, 'background', lang);
    final chosen = backgrounds.where((e) => e.id == draft.backgroundId).firstOrNull;
    Widget? detail;
    if (chosen != null) {
      final abilities = backgroundAbilityCodes(chosen);
      final inc = draft.bgIncrease;
      final two = [for (final e in inc.entries) if (e.value == 2) e.key];
      final one = [for (final e in inc.entries) if (e.value == 1) e.key];
      final tools = backgroundToolChoice(chosen);
      final label = AtlasText.subtitle.copyWith(color: p.textSecondary);
      detail = CreationDetailCard(
        entry: chosen,
        facts: [
          for (final s in backgroundSkills(chosen)) name(s),
          if (backgroundFeat(chosen) case final f?) l10n.creationFeat(name(f)),
          if (tools.length == 1) name(tools.single),
        ],
        children: [
          if (tools.length > 1) ...[
            CreationSectionTitle(l10n.creationTool),
            CreationChips(
              keyPrefix: 'creation-tool',
              options: [for (final t in tools) (t, name(t))],
              selected: [?draft.bgTool],
              onChanged: (l) => change((d) => d.withBgTool(l.firstOrNull)),
            ),
          ],
          CreationSectionTitle(l10n.creationIncreaseTitle),
          CreationChips(
            keyPrefix: 'creation-increase',
            options: [('two', l10n.creationIncreaseTwo), ('three', l10n.creationIncreaseThree)],
            selected: [?_mode],
            onChanged: (l) {
              setState(() => _mode = l.firstOrNull);
              change((d) => d.withIncrease(l.firstOrNull == 'three' ? {for (final a in abilities) a: 1} : const {}));
            },
          ),
          if (_mode == 'two') ...[
            const SizedBox(height: AtlasSpacing.xs),
            Text(l10n.creationIncreasePlusTwo, style: label),
            CreationChips(
              keyPrefix: 'creation-plus2',
              options: [for (final a in abilities) (a, abbr(a))],
              selected: two,
              onChanged: (l) => change((d) => d.withIncrease({
                    for (final a in l) a: 2,
                    for (final a in one) if (!l.contains(a)) a: 1,
                  })),
            ),
            Text(l10n.creationIncreasePlusOne, style: label),
            CreationChips(
              keyPrefix: 'creation-plus1',
              options: [for (final a in abilities) if (!two.contains(a)) (a, abbr(a))],
              selected: one,
              onChanged: (l) => change((d) => d.withIncrease({for (final a in two) a: 2, for (final a in l) a: 1})),
            ),
          ],
        ],
      );
    }
    return CreationTwoPanes(
      main: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final b in backgrounds) ...[
          AtlasChoiceCard(
            key: Key('creation-background-${b.id}'),
            leading: EntryIcon(entry: b, size: 40),
            title: b.displayName(lang),
            description: [
              l10n.creationIncreases(backgroundAbilityCodes(b).map(abbr).join(l10n.compSpeciesOr)),
              if (backgroundFeat(b) case final f?) l10n.creationFeat(name(f)),
              if (creationUnusable(b).isNotEmpty) l10n.creationMissingData,
            ].join('\n'),
            selected: b.id == draft.backgroundId,
            enabled: creationUnusable(b).isEmpty,
            onTap: () => change((d) => d.withBackground(b.id)),
          ),
          const SizedBox(height: AtlasSpacing.sm),
        ],
      ]),
      side: detail,
    );
  }
}
