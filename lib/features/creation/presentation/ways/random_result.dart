// CREAZIONE — il risultato del Personaggio casuale (disegno "casuale", 30/12/2026): cornice
// dorata con PF, CA e iniziativa (la velocità è nel Riepilogo), una riga per classe, specie, background, punteggi e abilità con "Blocca", Lucien,
// "Tieni questo personaggio" e "Rigenera il resto". Punteggi e abilità dipendono dalle origini:
// bloccarli blocca anche quelle (creation_random.dart), e la frase sotto le righe lo dice.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_selection.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../core/widgets/mascot/atlas_mascot.dart';
import '../../../../core/widgets/mascot/atlas_speech_bubble.dart';
import '../../../../core/widgets/mascot/lucien_mood.dart';
import '../../domain/creation_random.dart';
import '../../domain/creation_steps.dart';
import '../../domain/creation_view.dart';
import '../creation_ability_card.dart' show signedNumber;
import '../creation_hero_card.dart';
import '../creation_layout.dart';
import '../creation_names.dart';
import '../creation_theme.dart';

/// Altezza di Lucien accanto al fumetto.
const double _lucienSize = 88;

class RandomResultView extends StatelessWidget {
  const RandomResultView({super.key, required this.view, required this.locks, required this.onLock, required this.onKeep, required this.onRoll});

  final CreationView view;
  final Set<RandomLock> locks;
  final ValueChanged<RandomLock> onLock;
  final VoidCallback onKeep;
  final VoidCallback onRoll;

  String _value(BuildContext context, CreationNames names, RandomLock l) {
    final l10n = context.l10n;
    final d = view.draft;
    String score(String a, String v) => '${l10n.ruleAbilityAbbr(a)} $v';
    switch (l) {
      case RandomLock.classe:
        return names.entry(d.classId!);
      case RandomLock.specie:
        return names.summary(view, CreationStep.specie, true);
      case RandomLock.background:
        final up = d.bgIncrease.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
        return '${names.entry(d.backgroundId!)}: ${[for (final e in up) score(e.key, signedNumber(e.value))].join(', ')}';
      case RandomLock.punteggi:
        final top = view.scores.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
        return [for (final e in top.take(3)) score(e.key, '${e.value}')].join(', ');
      case RandomLock.abilita:
        final all = [for (final s in view.skills) names.entry(s)]..sort();
        final first = all.take(2).join(', ');
        return all.length > 2 ? l10n.creationRandomMore(first, all.length - 2) : first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final names = CreationNames.of(context, view.catalog);
    const size = Size.fromHeight(AtlasLayout.minTouchTarget);
    return CreationTwoPanes(
      main: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        CreationFrameCard(
          view: view,
          gold: true,
          numbers: const ['hp', 'ac', 'initiative'],
          lines: [
            Text(names.hero(view), key: const Key('creation-hero-name'), style: AtlasText.sectionTitle.copyWith(color: p.gold).withTitleFont(context)),
            Text(names.who(view), key: const Key('creation-hero-who'), style: AtlasText.body.copyWith(color: p.textSecondary, height: 1.2)),
          ],
        ),
        const SizedBox(height: AtlasSpacing.sm2),
        CreationCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final (i, l) in RandomLock.values.indexed) ...[
              if (i > 0) Divider(height: 1, color: p.border),
              _row(context, l, _value(context, names, l)),
            ],
          ]),
        ),
        const SizedBox(height: AtlasSpacing.sm),
        Text(l10n.creationRandomLockNote, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
      ]),
      side: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          const AtlasMascot(mood: LucienMood.saluta, size: _lucienSize),
          Expanded(child: AtlasSpeechBubble(speaker: l10n.mascotName, text: l10n.creationRandomLucien)),
        ]),
        const SizedBox(height: AtlasSpacing.md),
        FilledButton(
          key: const Key('random-keep'),
          style: FilledButton.styleFrom(minimumSize: size, backgroundColor: p.gold, foregroundColor: p.readableOn(p.gold)),
          onPressed: onKeep,
          child: Text(l10n.creationRandomKeep, textAlign: TextAlign.center),
        ),
        const SizedBox(height: AtlasSpacing.sm),
        OutlinedButton.icon(
          key: const Key('random-again'),
          style: OutlinedButton.styleFrom(minimumSize: size),
          onPressed: onRoll,
          icon: const AtlasIcon(AtlasIcons.setDice),
          label: Text(l10n.creationRandomAgain, textAlign: TextAlign.center),
        ),
        const SizedBox(height: AtlasSpacing.sm),
        Text(l10n.creationRandomNote, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
      ]),
    );
  }

  Widget _row(BuildContext context, RandomLock l, String value) {
    final l10n = context.l10n;
    final p = context.atlas;
    final locked = locks.contains(l);
    final title = l10n.creationRandomRow(l.name);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AtlasLayout.isPhone(context) ? AtlasSpacing.xs / 2 : AtlasSpacing.sm),
      child: LayoutBuilder(builder: (context, c) {
        final text = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold, height: 1.2)),
          Text(value, key: Key('random-value-${l.name}'), style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
        ]);
        final button = Semantics(
          button: true,
          toggled: locked,
          label: '$title: ${l10n.creationRandomLock(locked ? 'on' : 'off')}',
          excludeSemantics: true,
          child: OutlinedButton(
            key: Key('random-lock-${l.name}'),
            style: creationSmallButton(context).copyWith(
              backgroundColor: locked ? WidgetStatePropertyAll(Color.alphaBlend(p.selection.fill(p), p.surface)) : null,
              foregroundColor: locked ? WidgetStatePropertyAll(p.selection.title) : null,
              side: locked ? WidgetStatePropertyAll(BorderSide(color: p.primary)) : null,
            ),
            onPressed: () => onLock(l),
            child: Text(l10n.creationRandomLock(locked ? 'on' : 'off')),
          ),
        );
        final icon = locked ? Icon(Icons.lock_outline, color: p.gold) : AtlasIcon(AtlasIcons.setDice, color: p.primary);
        if (AtlasLayout.isCramped(c.maxWidth, MediaQuery.textScalerOf(context).scale(1))) {
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [icon, const SizedBox(width: AtlasSpacing.sm2), Expanded(child: text)]),
            const SizedBox(height: AtlasSpacing.sm),
            button,
          ]);
        }
        return Row(children: [icon, const SizedBox(width: AtlasSpacing.sm2), Expanded(child: text), const SizedBox(width: AtlasSpacing.sm), button]);
      }),
    );
  }
}
