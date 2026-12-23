// PERSONAGGI — sezione "Borsa" della scheda (F5.4, 22/12/2026).
// Le 5 monete (REG029, icone MON001–MON005) con − e +; toccando il numero si scrive la
// quantità esatta (pop-up comune). Totale in mo, "Cambia in MO" con conferma (il valore
// non cambia mai) e l'interruttore "Conta il peso delle monete" (REG030), spento
// all'inizio: in futuro lo deciderà il DM nella campagna. Nessuna regola qui: i conti sono
// in lib/rules/ e in purse_actions.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../core/widgets/icons/item_icon.dart';
import '../../../../core/widgets/inputs/atlas_number_popup.dart';
import '../../../../core/widgets/inputs/atlas_number_stepper.dart';
import '../../../../rules/rules.dart';
import '../../../settings/provider/regional_provider.dart';
import '../../domain/character.dart';
import '../../domain/character_limits.dart';
import '../../domain/purse_actions.dart';
import 'sheet_edit.dart';
import 'sheet_section.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';

/// Ordine delle monete a schermo: dalla più preziosa.
const List<Coin> purseOrder = [Coin.pp, Coin.gp, Coin.ep, Coin.sp, Coin.cp];

class PurseSection extends ConsumerWidget {
  const PurseSection({super.key, required this.character, required this.editable});

  final Character character;
  final bool editable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final f = ref.watch(atlasFormatsProvider);
    final purse = character.play.purse;
    final gold = f.number(valueIn(Coin.gp, totalCp(purse)));
    final coins = purse.values.fold<int>(0, (a, b) => a + b);
    final exchanged = exchangeToGold(purse)..removeWhere((_, v) => v == 0);
    final alreadyGold = exchanged.length == purse.length && exchanged.entries.every((e) => purse[e.key] == e.value);
    void change(Character Function(Character) fn) => applyCharacterChange(ref, character, fn);

    Widget row(Coin coin) {
      final name = '${l10n.characterCoinName(coin.code)} (${l10n.ruleCoinAbbr(coin.code)})';
      final count = character.play.coins(coin);
      final label = Row(
        children: [
          ItemIcon(itemId: coin.code, size: 32),
          const SizedBox(width: AtlasSpacing.sm),
          Expanded(
            child: Text(name, style: AtlasText.body.copyWith(color: p.textPrimary)),
          ),
        ],
      );
      final stepper = AtlasNumberStepper(
        key: Key('coin-${coin.code}'),
        value: count,
        max: maxCoinsPerType,
        enabled: editable,
        decreaseLabel: l10n.characterCoinLess(name),
        increaseLabel: l10n.characterCoinMore(name),
        valueLabel: l10n.characterCoinCount(name, count),
        onChanged: (v) => change((c) => addCoins(c, coin, v - count)),
        onTapValue: () async {
          final n = await showAtlasNumberInput(
            context,
            title: l10n.characterCoinHowMany(name),
            initial: count,
            min: 0,
            max: maxCoinsPerType,
          );
          if (n != null) {
            change((c) => addCoins(c, coin, n - c.play.coins(coin)));
          }
        },
      );
      // Righe strette (telefono piccolo, testo grande): − numero + sotto il nome.
      return LayoutBuilder(
        builder: (context, box) {
          if (AtlasLayout.isCramped(box.maxWidth, MediaQuery.textScalerOf(context).scale(1))) {
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [label, stepper]);
          }
          return Row(
            children: [
              Expanded(child: label),
              stepper,
            ],
          );
        },
      );
    }

    Future<void> exchange() async {
      final ok = await showAtlasConfirm(
        context,
        title: l10n.characterExchangeTitle,
        message: l10n.characterExchangeBody(gold),
        confirmText: l10n.characterExchange,
      );
      if (ok) change(exchangePurseToGold);
    }

    return SheetSection(
      icon: const ItemIcon(itemId: 'MON004', size: 24),
      title: l10n.characterPurse,
      children: [
        for (final coin in purseOrder) row(coin),
        const SizedBox(height: AtlasSpacing.sm),
        Text(
          l10n.characterPurseTotal(gold),
          key: const Key('purse-total'),
          style: AtlasText.optionTitle.copyWith(color: p.textPrimary),
        ),
        const SizedBox(height: AtlasSpacing.sm),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            key: const Key('purse-exchange'),
            onPressed: editable && !alreadyGold && purse.isNotEmpty ? exchange : null,
            icon: const AtlasIcon(AtlasIcons.setCoinExchange),
            label: Text(alreadyGold && purse.isNotEmpty ? l10n.characterExchangeDone : l10n.characterExchange),
          ),
        ),
        SwitchListTile(
          key: const Key('purse-coin-weight'),
          contentPadding: EdgeInsets.zero,
          value: character.play.countCoinWeight,
          activeThumbColor: p.primary,
          title: Text(l10n.characterCoinWeight, style: AtlasText.body.copyWith(color: p.textPrimary)),
          subtitle: Text(
            l10n.characterCoinWeightHelp(f.weight(1), coins, f.weight(coinWeightLb(coins))),
            style: AtlasText.subtitle.copyWith(color: p.textMuted),
          ),
          onChanged: editable ? (on) => change((c) => setCountCoinWeight(c, on)) : null,
        ),
      ],
    );
  }
}
