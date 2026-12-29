// COMPENDIO — "Tira dalla carta" (24/12/2026): sotto il testo di un incantesimo con dati
// di comportamento (spell_action_providers.dart), i pulsanti "Tira danni", "Tira cura" e
// "Tira PF temporanei". Si sceglie lo slot (o il livello del personaggio per i trucchetti);
// il modificatore da incantatore lo scrive il giocatore se serve (mai inventato, mai la
// Forza); il critico solo per gli incantesimi con tiro per colpire o per i danni aggiunti
// a un colpo (Sortilegio, punizioni…), raggio per raggio se i raggi sono più di uno; se i
// danni si tirano solo in un caso preciso, una frase lo dice accanto ai pulsanti. Il risultato si
// spiega in un pop-up e non si applica a nessuno. Funziona senza rete (tutto locale).
// Dadi: quelli dell'app (core/dice/dice_service.dart). Calcolo: rules/incantesimi/spell_roll.dart.
// 28/12/2026: seguono Torre > Gameplay come ogni "Tira" (rollsWithRealDice, dice_roll_action.dart):
// su Manuale si scrive il totale di ogni gruppo di dadi veri e Atlas somma numeri fissi e modificatore.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/dice/dice_provider.dart';
import '../../../core/dice/dice_type.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/cards/atlas_card.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../features/settings/presentation/widgets/gameplay/dice_roll_action.dart';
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
  /// Dardi/raggi con il critico (da 0). Con un solo bersaglio si usa solo lo 0.
  final Set<int> _crits = {};
  final _mod = TextEditingController();

  @override
  void dispose() {
    _mod.dispose();
    super.dispose();
  }

  int _die(int sides) => ref.read(diceServiceProvider).roll(DiceType.values.firstWhere((t) => t.sides == sides)).naturalRoll;

  /// Modificatore scritto (accetta anche il meno tipografico); null se vuoto o non valido.
  int? get _modValue => int.tryParse(_mod.text.trim().replaceAll('−', '-').replaceAll('+', ''));

  Future<void> _roll(SpellAction a, int level, Set<SpellRollKind> kinds, int instances) async {
    final l10n = context.l10n;
    final mod = _modValue;
    final usesMod = a.rolls.any((r) => kinds.contains(r.kind) && r.addMod);
    if (usesMod && mod == null) {
      await showAtlasMessage(context, l10n.spellRollModMissing);
      return;
    }
    final crits = _crits.where((i) => i < instances).toSet();
    final plan = planSpellRoll(a, level);
    List<int>? real;
    if (rollsWithRealDice(ref)) {
      real = await askRealDiceTotals(context, spellDiceGroups(a, plan, kinds: kinds, critical: crits));
      if (real == null || !mounted) return;
    }
    final result = rollSpell(a, plan, kinds: kinds, die: _die, mod: mod, critical: crits, manualTotals: real);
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
    final instances = planSpellRoll(a, level).instances;
    final muted = AtlasText.body.copyWith(color: context.atlas.textMuted);
    final body = AtlasText.body.copyWith(color: context.atlas.textPrimary);
    final lang = Localizations.localeOf(context).languageCode;
    const tall = Size(0, AtlasLayout.minTouchTarget);
    return Padding(
      padding: const EdgeInsets.only(top: AtlasSpacing.md),
      child: AtlasCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l10n.spellRollTitle, style: AtlasText.sectionTitle.copyWith(color: context.atlas.textPrimary)),
          if (!view.entry.isApproved) Text(l10n.spellRollDraft, style: muted.copyWith(color: context.atlas.warning)),
          // 29/12/2026: solo tiro per colpire o tiro salvezza, niente dadi (es. Blocca persone).
          if (a.rolls.isEmpty) ...[
            const SizedBox(height: AtlasSpacing.sm),
            if (a.attack != null) Text(l10n.spellFactAttack(a.attack!.name), key: const Key('spell-roll-attack-only'), style: body),
            if (a.save != null) Text(l10n.spellFactSave(codeName(ref, a.save!.code, lang)), key: const Key('spell-roll-save-only'), style: body),
            Text(l10n.spellRollNoDice, style: muted),
          ] else ...[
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
          if (a.canCrit && instances == 1)
            Row(children: [
              Expanded(child: Text(l10n.spellRollCritical, style: AtlasText.body.copyWith(color: context.atlas.textPrimary))),
              Switch(
                key: const Key('spell-roll-critical'),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                value: _crits.contains(0),
                onChanged: (v) => setState(() => v ? _crits.add(0) : _crits.remove(0)),
              ),
            ]),
          if (a.canCrit && instances > 1) ...[
            Text(l10n.spellRollCritRays, style: muted),
            Wrap(spacing: AtlasSpacing.sm, children: [
              for (var i = 0; i < instances; i++)
                FilterChip(
                  key: Key('spell-roll-crit-$i'),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  label: Text(l10n.spellRollInstance(i + 1)),
                  selected: _crits.contains(i),
                  onSelected: (v) => setState(() => v ? _crits.add(i) : _crits.remove(i)),
                ),
            ]),
          ],
          if (a.trigger != null) Text(l10n.spellTrigger(a.trigger!), key: const Key('spell-roll-trigger'), style: muted),
          const SizedBox(height: AtlasSpacing.sm),
          Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.sm, children: [
            if (a.has(SpellRollKind.damage))
              FilledButton(
                key: const Key('spell-roll-damage'),
                style: FilledButton.styleFrom(minimumSize: tall),
                onPressed: () => _roll(a, level, {SpellRollKind.damage}, instances),
                child: Text(l10n.spellRollDamage),
              ),
            if (a.has(SpellRollKind.heal))
              FilledButton(
                key: const Key('spell-roll-heal'),
                style: FilledButton.styleFrom(minimumSize: tall),
                onPressed: () => _roll(a, level, {SpellRollKind.heal}, instances),
                child: Text(l10n.spellRollHeal),
              ),
            if (a.has(SpellRollKind.tempHp))
              FilledButton(
                key: const Key('spell-roll-temp'),
                style: FilledButton.styleFrom(minimumSize: tall),
                onPressed: () => _roll(a, level, {SpellRollKind.tempHp}, instances),
                child: Text(l10n.spellRollTempHp),
              ),
            // 29/12/2026: dado da sommare o sottrarre (Benedizione, Anatema, Guida).
            if (a.has(SpellRollKind.bonus) || a.has(SpellRollKind.penalty))
              FilledButton(
                key: const Key('spell-roll-bonus'),
                style: FilledButton.styleFrom(minimumSize: tall),
                onPressed: () => _roll(a, level, {SpellRollKind.bonus, SpellRollKind.penalty}, instances),
                child: Text(l10n.spellRollBonus),
              ),
          ]),
          ],
        ]),
      ),
    );
  }
}
