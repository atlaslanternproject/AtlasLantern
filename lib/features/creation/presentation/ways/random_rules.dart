// CREAZIONE — le regole del Personaggio casuale (disegno "casuale-regole", 30/12/2026):
// Equilibrato, Tutto a caso, Una parte la scelgo io (classe, specie o background fissati). Il
// livello di partenza del disegno non c'è: si comincia sempre dal 1°.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/cards/atlas_card.dart';
import '../../../../core/widgets/cards/atlas_choice_card.dart';
import '../../data/creation_view_provider.dart';
import '../../domain/creation_draft.dart';
import '../../domain/creation_options.dart';
import '../../domain/creation_random.dart';
import '../creation_layout.dart';

/// Regole scelte: [choose] = "Una parte la scelgo io", con le voci fissate in [keep].
class RandomRules {
  const RandomRules({this.wild = false, this.choose = false, this.classId, this.speciesId, this.backgroundId});

  final bool wild;
  final bool choose;
  final String? classId;
  final String? speciesId;
  final String? backgroundId;

  RandomMode get mode => wild ? RandomMode.wild : RandomMode.balanced;
  CreationDraft get keep => choose ? CreationDraft(classId: classId, speciesId: speciesId, backgroundId: backgroundId) : const CreationDraft();
  Set<RandomLock> get locks => {
        if (choose && classId != null) RandomLock.classe,
        if (choose && speciesId != null) RandomLock.specie,
        if (choose && backgroundId != null) RandomLock.background,
      };
}

class RandomRulesView extends ConsumerWidget {
  const RandomRulesView({super.key, required this.rules, required this.onChange, required this.onRoll});

  final RandomRules rules;
  final ValueChanged<RandomRules> onChange;
  final VoidCallback onRoll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final lang = Localizations.localeOf(context).languageCode;
    final visible = ref.watch(creationCatalogProvider).byId.values;
    final now = rules.choose ? 'choose' : (rules.wild ? 'wild' : 'balanced');

    Widget fix(String type, String? value, RandomRules Function(String?) change) => Padding(
          padding: const EdgeInsets.only(top: AtlasSpacing.sm),
          child: DropdownButtonFormField<String?>(
            key: Key('random-fix-$type'),
            initialValue: value,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.creationRandomFix(type)),
            items: [
              DropdownMenuItem(value: null, child: Text(l10n.creationRandomFate, overflow: TextOverflow.ellipsis)),
              for (final e in creationEntries(visible, type, lang))
                if (creationUnusable(e).isEmpty) DropdownMenuItem(value: e.id, child: Text(e.displayName(lang), overflow: TextOverflow.ellipsis)),
            ],
            onChanged: (v) => onChange(change(v)),
          ),
        );

    return CreationTwoPanes(
      main: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final m in const ['balanced', 'wild', 'choose']) ...[
          AtlasChoiceCard(
            key: Key('random-mode-$m'),
            title: l10n.creationRandomMode(m),
            description: l10n.creationRandomModeHint(m),
            selected: m == now,
            onTap: () => onChange(RandomRules(
                wild: m == 'wild', choose: m == 'choose', classId: rules.classId, speciesId: rules.speciesId, backgroundId: rules.backgroundId)),
          ),
          const SizedBox(height: AtlasSpacing.sm),
        ],
        if (rules.choose)
          AtlasCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              fix('class', rules.classId, (v) => RandomRules(choose: true, classId: v, speciesId: rules.speciesId, backgroundId: rules.backgroundId)),
              fix('species', rules.speciesId, (v) => RandomRules(choose: true, classId: rules.classId, speciesId: v, backgroundId: rules.backgroundId)),
              fix('background', rules.backgroundId, (v) => RandomRules(choose: true, classId: rules.classId, speciesId: rules.speciesId, backgroundId: v)),
            ]),
          ),
      ]),
      side: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AtlasCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l10n.creationRandomHow, style: AtlasText.optionTitle.copyWith(color: p.textPrimary).withTitleFont(context)),
            for (final (i, (icon, id)) in const [
              (Icons.shield_outlined, 'rules'),
              (Icons.psychology_outlined, 'scores'),
              (Icons.backpack_outlined, 'gear'),
              (Icons.edit_outlined, 'story'),
            ].indexed) ...[
              if (i > 0) Divider(height: 1, color: p.border),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AtlasSpacing.sm),
                child: Row(children: [
                  Icon(icon, color: p.primary),
                  const SizedBox(width: AtlasSpacing.sm2),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(l10n.creationRandomHowTitle(id), style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold, height: 1.2)),
                      Text(l10n.creationRandomHowBody(id), style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
                    ]),
                  ),
                ]),
              ),
            ],
          ]),
        ),
        const SizedBox(height: AtlasSpacing.md),
        FilledButton.icon(
          key: const Key('random-roll'),
          style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget), backgroundColor: p.gold, foregroundColor: p.readableOn(p.gold)),
          onPressed: onRoll,
          icon: const Icon(Icons.casino_outlined),
          label: Text(l10n.creationRandomRoll),
        ),
      ]),
    );
  }
}
