// SCHEDA, STATO DI GIOCO — i punti ferita accanto al ritratto (disegni "scheda" e "scheda-battaglia",
// 31/12/2026): "−  40 / 40 PF  +" e "−  0 temp.  +". Il tocco sul numero apre "Perché questo numero?"
// dei PF massimi. Sul computer ([wide]) ogni riga ha il suo nome sopra. [editable] spento = si guarda.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_radius.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../domain/state/sheet_state.dart';
import '../sheet_colors.dart';
import 'amount_pad.dart';
import 'hp_flow.dart';

class HpPanel extends ConsumerWidget {
  const HpPanel({super.key, required this.characterId, required this.view, required this.editable, required this.wide, required this.onWhy});

  final String characterId;
  final SheetState view;
  final bool editable;
  final bool wide;
  final VoidCallback? onWhy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n, p = context.atlas, hp = view.hp, temp = view.raw.temp;
    final small = AtlasText.body.copyWith(color: p.textPrimary, height: 1.2);
    final big = AtlasText.optionTitle.copyWith(height: 1.2);
    Widget pill(String id, List<InlineSpan> text, String spoken, AmountKind less, AmountKind more, {bool canLess = true, bool canMore = true, VoidCallback? onTap}) {
      Widget button(String side, IconData icon, AmountKind kind, bool on) => IconButton(
            key: Key('$id-$side'),
            tooltip: l10n.playAmountTitle(kind.name),
            constraints: const BoxConstraints(minWidth: AtlasLayout.minTouchTarget, minHeight: AtlasLayout.minTouchTarget),
            onPressed: editable && on ? () => changeHitPoints(context, ref, characterId, kind) : null,
            icon: Icon(icon),
          );
      return Material(
        color: p.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.lg), side: BorderSide(color: p.border)),
        clipBehavior: Clip.antiAlias,
        child: Row(children: [
          button('less', Icons.remove, less, canLess),
          Expanded(
            child: Semantics(
              label: spoken,
              button: onTap != null,
              excludeSemantics: true,
              child: InkWell(
                key: Key('$id-value'),
                onTap: onTap,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
                  child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: Text.rich(TextSpan(children: text), maxLines: 1))),
                ),
              ),
            ),
          ),
          button('more', Icons.add, more, canMore),
        ]),
      );
    }

    Widget name(IconData icon, Color color, String text) => Padding(
          padding: const EdgeInsets.only(bottom: AtlasSpacing.xs),
          child: Row(children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: AtlasSpacing.sm),
            Flexible(child: Text(text, style: AtlasText.subtitle.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold, height: 1.2))),
          ]),
        );
    final color = hp == null || hp.current * 2 > hp.max ? sheetReadable(p, p.gold) : sheetReadable(p, p.error);
    final life = pill(
      'hp',
      hp == null
          ? [TextSpan(text: '—', style: big.copyWith(color: p.textPrimary))]
          : [TextSpan(text: '${hp.current}', style: big.copyWith(color: color)), TextSpan(text: ' / ${wide ? '${hp.max}' : l10n.playHpOf(hp.max)}', style: small)],
      hp == null ? l10n.playHpUnknown : l10n.playHpSpoken(hp.current, hp.max),
      AmountKind.damage,
      AmountKind.heal,
      canLess: hp != null,
      canMore: hp != null && hp.current < hp.max,
      onTap: onWhy,
    );
    final extra = pill(
      'temp',
      [TextSpan(text: '$temp', style: big.copyWith(color: p.textPrimary)), if (!wide) TextSpan(text: ' ${l10n.playTempShort}', style: small)],
      l10n.playTempSpoken(temp),
      AmountKind.tempOff,
      AmountKind.temp,
      canLess: temp > 0,
    );
    const gap = SizedBox(height: AtlasSpacing.sm);
    return Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (wide) name(Icons.favorite_border, p.gold, l10n.playHp),
      life,
      gap,
      if (wide) name(Icons.shield_outlined, p.primary, l10n.playTemp),
      extra,
    ]);
  }
}
