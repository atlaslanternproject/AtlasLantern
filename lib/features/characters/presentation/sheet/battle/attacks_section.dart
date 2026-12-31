// SCHEDA, BATTAGLIA — gli attacchi con "Tira" (31/12/2026, disegno "scheda-battaglia"). Il tiro è quello
// comune (compendium/presentation/attack_roll.dart): segue i dadi scelti in Torre > Gameplay, tira già
// con svantaggio quando la regola lo dice e non si applica a nessuno. Un'arma versatile chiede prima
// se è a una o due mani. Il tocco sulla riga apre la carta della Biblioteca.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../compendium/presentation/attack_roll.dart';
import '../../../../../compendium/presentation/browse/entry_viewer.dart';
import '../../../../../compendium/presentation/entry_icon.dart';
import '../../../../../compendium/providers/spell_action_providers.dart';
import '../../../../../core/dice/dice_mode.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_radius.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../rules/rules.dart';
import '../../../../settings/provider/settings_provider.dart';
import '../../../domain/character.dart';
import '../../../domain/sheet/sheet_attacks.dart';
import '../../../domain/state/state_effects.dart';
import '../../../providers/game_state_provider.dart';
import '../../../providers/sheet_providers.dart';
import '../sheet_card.dart';
import '../sheet_frame.dart';
import 'attack_words.dart';
import 'binding_rows.dart';

const double _iconSize = 36;
const double _iconBox = 64;

class AttacksSection extends ConsumerWidget {
  const AttacksSection({super.key, required this.character, required this.feet, required this.editable});

  final Character character;
  final String Function(int feet) feet;
  final bool editable;

  Future<void> _roll(BuildContext context, WidgetRef ref, AttackWords words, SheetAttack a, StateEffects fx) async {
    final l10n = context.l10n;
    var damage = a.damage;
    if (a.twoHands case final both?) {
      final two = await showAtlasPopup<bool>(
        context,
        (c) => AtlasPopup(title: words.name(a), message: l10n.attackHands, actions: [
          AtlasPopupButton(key: const Key('attack-one-hand'), text: '${l10n.attackOneHand}: ${a.damage}', onPressed: () => Navigator.pop(c, false)),
          AtlasPopupButton(key: const Key('attack-two-hands'), text: '${l10n.attackBothHands}: $both', onPressed: () => Navigator.pop(c, true)),
        ]),
      );
      if (two == null || !context.mounted) return;
      if (two) damage = both;
    }
    final good = fx.attack.advantage > 0, bad = a.trouble.isNotEmpty || fx.attack.disadvantage > 0;
    await rollAttack(
      context,
      ref,
      name: words.name(a),
      bonus: a.hit == null ? null : a.hit!.value + fx.d20,
      damage: [damage],
      times: a.times,
      // Vantaggio e svantaggio insieme si annullano (REG008).
      mode: a.hit == null || good == bad ? RollMode.normal : (good ? RollMode.advantage : RollMode.disadvantage),
      notes: [if (a.dc != null) words.hit(a), for (final t in a.trouble) l10n.attackTrouble(t.name), ...words.extraNotes(a), if (a.hit != null) ..._state(l10n, fx)],
    );
  }

  /// Che cosa cambiano condizioni e Indebolimento, a parole.
  List<String> _state(AppLocalizations l10n, StateEffects fx) => [
        if (fx.noActions) l10n.playAttackState('noActions'),
        if (fx.attack.disadvantage > 0) l10n.playAttackState('disadvantage'),
        if (fx.attack.advantage > 0) l10n.playAttackState('advantage'),
        if (fx.d20 < 0) l10n.playAttackExhaustion(fx.d20),
      ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final catalog = ref.watch(sheetCatalogProvider);
    final actions = {for (final e in ref.watch(spellActionsProvider).entries) e.key: e.value.action};
    final fx = ref.watch(gameStateProvider) ? StateEffects(character.play.state, catalog) : const StateEffects.none();
    final attacks = sheetAttacks(character, catalog, actions);
    if (attacks.isEmpty) return AtlasErrorBox(key: const Key('attacks-none'), message: l10n.attackNone, info: true);
    final words = AttackWords(l10n, catalog, Localizations.localeOf(context).languageCode, feet);
    final muted = AtlasText.subtitle.copyWith(color: p.textSecondary, height: 1.2);
    final manual = ref.watch(settingsControllerProvider) == DiceMode.manual;
    final untrained = attacks.any((a) => a.trouble.contains(AttackTrouble.untrainedArmor));

    final wide = SheetFrame.isWide(context);

    Widget icon(SheetAttack a) => a.entry == null ? Icon(Icons.back_hand_outlined, size: _iconSize, color: p.primary) : EntryIcon(entry: a.entry!, size: _iconSize);
    // Computer: icona nel suo riquadro scuro.
    Widget framed(Widget child) => Container(
          width: _iconBox,
          height: _iconBox,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: p.backgroundSecondary, border: Border.all(color: p.border), borderRadius: BorderRadius.circular(AtlasRadius.md)),
          child: child,
        );

    Widget row(SheetAttack a) {
      final text = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(words.name(a), style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold, height: 1.2)),
        if (wide) ...[
          Text(words.hit(a), style: AtlasText.body.copyWith(color: p.textPrimary, height: 1.2)),
          Text(words.detail(a), style: muted),
        ] else
          Text(words.short(a), style: muted),
        if (words.extraNames(a) case final names when names.isNotEmpty) Text(names, style: muted.copyWith(color: p.gold)),
        if (a.wielded) Text(l10n.itemWorn('weapon'), style: muted.copyWith(color: p.gold)),
        for (final t in a.trouble) Text(l10n.attackTrouble(t.name), style: muted.copyWith(color: p.warning)),
      ]);
      final info = InkWell(
        key: Key('attack-${a.id}'),
        onTap: a.entry == null ? null : () => openEntryViewer(context, [a.entry!], 0),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
          child: Row(children: [
            wide ? framed(icon(a)) : icon(a),
            const SizedBox(width: AtlasSpacing.sm2),
            Expanded(child: text),
          ]),
        ),
      );
      final roll = Semantics(
        label: l10n.monsterRollLabel(words.name(a)),
        button: true,
        excludeSemantics: true,
        child: FilledButton.icon(
          key: Key('attack-roll-${a.id}'),
          style: FilledButton.styleFrom(minimumSize: const Size(0, AtlasLayout.minTouchTarget), backgroundColor: p.gold, foregroundColor: p.readableOn(p.gold)),
          onPressed: () => _roll(context, ref, words, a, fx),
          icon: const Icon(Icons.casino_outlined),
          label: Text(l10n.monsterRoll),
        ),
      );
      return Container(
        padding: wide ? const EdgeInsets.all(AtlasSpacing.sm2) : const EdgeInsets.symmetric(vertical: AtlasSpacing.xs),
        decoration: wide ? BoxDecoration(border: Border.all(color: p.border), borderRadius: BorderRadius.circular(AtlasRadius.md)) : null,
        child: LayoutBuilder(
          builder: (context, c) => AtlasLayout.isCramped(c.maxWidth, MediaQuery.textScalerOf(context).scale(1))
              ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [info, const SizedBox(height: AtlasSpacing.xs), roll])
              : Row(children: [Expanded(child: info), const SizedBox(width: AtlasSpacing.sm), roll]),
        ),
      );
    }

    return SheetCard(
      key: const Key('attacks'),
      title: wide ? l10n.attackTitle : null,
      icon: const Icon(Icons.gavel),
      trailing: wide ? _DiceChip(text: l10n.attackDiceChip(manual ? 'manual' : 'auto')) : null,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final (i, a) in attacks.indexed) ...[if (i > 0) wide ? const SizedBox(height: AtlasSpacing.sm) : Divider(height: 1, color: p.border), row(a)],
        const SizedBox(height: AtlasSpacing.sm),
        if (editable) BindingRows(character: character, catalog: catalog),
        for (final t in _state(l10n, fx)) Text(t, style: muted.copyWith(color: p.warning)),
        if (untrained) Text(l10n.attackNoSpells, key: const Key('attack-no-spells'), style: muted.copyWith(color: p.warning)),
        if (!wide) Text(l10n.attackDiceMode(manual ? 'manual' : 'auto'), style: muted),
        Text(l10n.attackNote, style: muted),
      ]),
    );
  }
}

/// Chi tira i dadi (Torre > Gameplay), in alto a destra sul computer.
class _DiceChip extends StatelessWidget {
  const _DiceChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    return Container(
      key: const Key('attack-dice-mode'),
      padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.sm2, vertical: AtlasSpacing.xs),
      decoration: BoxDecoration(border: Border.all(color: p.border), borderRadius: BorderRadius.circular(AtlasRadius.lg)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.casino_outlined, size: 18, color: p.textPrimary),
        const SizedBox(width: AtlasSpacing.xs),
        Text(text, style: AtlasText.subtitle.copyWith(color: p.textPrimary, height: 1.2)),
      ]),
    );
  }
}
