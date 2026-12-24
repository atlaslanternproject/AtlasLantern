// COMPENDIO — "Tira dalla carta" (24/12/2026): sotto il testo di un incantesimo con dati
// di comportamento (spell_action_providers.dart), i pulsanti "Tira danni", "Tira cura" e
// "Tira PF temporanei". Si sceglie lo slot (o il livello del personaggio per i trucchetti);
// il modificatore da incantatore lo scrive il giocatore se serve (mai inventato, mai la
// Forza); il critico solo per gli incantesimi con tiro per colpire. Il risultato si
// spiega in un pop-up e non si applica a nessuno. Funziona senza rete (tutto locale).
// Dadi: quelli dell'app (core/dice/dice_service.dart). Calcolo: rules/incantesimi/spell_roll.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/dice/dice_service.dart';
import '../../../core/dice/dice_type.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/cards/atlas_card.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../rules/incantesimi/spell_action.dart';
import '../../../rules/incantesimi/spell_roll.dart';
import '../../domain/compendium_entry.dart';
import '../../providers/spell_action_providers.dart';
import 'spell_roll_result.dart';

class SpellRollSection extends ConsumerStatefulWidget {
  const SpellRollSection({super.key, required this.spell});

  /// Voce dell'incantesimo (SPL/CAN).
  final CompendiumEntry spell;

  @override
  ConsumerState<SpellRollSection> createState() => _SpellRollSectionState();
}

class _SpellRollSectionState extends ConsumerState<SpellRollSection> {
  int? _level;
  bool _critical = false;
  final _mod = TextEditingController();
  final _dice = DiceService();

  @override
  void dispose() {
    _mod.dispose();
    super.dispose();
  }

  int _die(int sides) => _dice.roll(DiceType.values.firstWhere((t) => t.sides == sides)).naturalRoll;

  /// Modificatore scritto (accetta anche il meno tipografico); null se vuoto o non valido.
  int? get _modValue => int.tryParse(_mod.text.trim().replaceAll('−', '-').replaceAll('+', ''));

  Future<void> _roll(SpellAction a, int level, Set<SpellRollKind> kinds) async {
    final l10n = context.l10n;
    final mod = _modValue;
    final usesMod = a.rolls.any((r) => kinds.contains(r.kind) && r.addMod);
    if (usesMod && mod == null) {
      await showAtlasMessage(context, l10n.spellRollModMissing);
      return;
    }
    final result = rollSpell(a, planSpellRoll(a, level), kinds: kinds, die: _die, mod: mod, critical: _critical);
    if (mounted) await showSpellRollResult(context, ref, a, result);
  }

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(spellActionsProvider)[widget.spell.id];
    if (view == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final a = view.action;
    final cantrip = a.cantrip != null || (widget.spell.data['level'] as num?)?.toInt() == 0;
    final base = (widget.spell.data['level'] as num?)?.toInt() ?? 1;
    final options = cantrip ? [for (var i = 1; i <= 20; i++) i] : [for (var i = base < 1 ? 1 : base; i <= 9; i++) i];
    final level = options.contains(_level) ? _level! : options.first;
    final muted = AtlasText.body.copyWith(color: context.atlas.textMuted);
    const tall = Size(0, AtlasLayout.minTouchTarget);
    return Padding(
      padding: const EdgeInsets.only(top: AtlasSpacing.md),
      child: AtlasCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l10n.spellRollTitle, style: AtlasText.sectionTitle.copyWith(color: context.atlas.textPrimary)),
          if (!view.entry.isApproved) Text(l10n.spellRollDraft, style: muted.copyWith(color: context.atlas.warning)),
          const SizedBox(height: AtlasSpacing.sm),
          Text(cantrip ? l10n.spellRollCharLevel : l10n.spellRollSlot, style: muted),
          DropdownButton<int>(
            key: const Key('spell-roll-level'),
            isExpanded: true,
            itemHeight: AtlasLayout.minTouchTarget,
            value: level,
            items: [
              for (final o in options)
                DropdownMenuItem(value: o, child: Text(cantrip ? '$o' : l10n.spellRollSlotValue(o))),
            ],
            onChanged: (v) => setState(() => _level = v),
          ),
          if (a.needsMod)
            TextField(
              key: const Key('spell-roll-mod'),
              controller: _mod,
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              decoration: InputDecoration(labelText: l10n.spellRollMod, hintText: l10n.spellRollModHint),
            ),
          if (a.attack != null && a.has(SpellRollKind.damage))
            Row(children: [
              Expanded(child: Text(l10n.spellRollCritical, style: AtlasText.body.copyWith(color: context.atlas.textPrimary))),
              Switch(
                key: const Key('spell-roll-critical'),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                value: _critical,
                onChanged: (v) => setState(() => _critical = v),
              ),
            ]),
          const SizedBox(height: AtlasSpacing.sm),
          Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.sm, children: [
            if (a.has(SpellRollKind.damage))
              FilledButton(
                key: const Key('spell-roll-damage'),
                style: FilledButton.styleFrom(minimumSize: tall),
                onPressed: () => _roll(a, level, {SpellRollKind.damage}),
                child: Text(l10n.spellRollDamage),
              ),
            if (a.has(SpellRollKind.heal))
              FilledButton(
                key: const Key('spell-roll-heal'),
                style: FilledButton.styleFrom(minimumSize: tall),
                onPressed: () => _roll(a, level, {SpellRollKind.heal}),
                child: Text(l10n.spellRollHeal),
              ),
            if (a.has(SpellRollKind.tempHp))
              FilledButton(
                key: const Key('spell-roll-temp'),
                style: FilledButton.styleFrom(minimumSize: tall),
                onPressed: () => _roll(a, level, {SpellRollKind.tempHp}),
                child: Text(l10n.spellRollTempHp),
              ),
          ]),
        ]),
      ),
    );
  }
}
