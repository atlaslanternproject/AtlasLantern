// CREAZIONE — carta di una caratteristica (mockup "crea-punteggi"): icona, nome, punteggio
// finale grande, modificatore (REG002) in un riquadro e da dove arriva ("14 + 1 dal background",
// REG054). La stella e il fondo azzurro segnano la primaria della classe. Si tocca per scegliere
// il numero; tenendo premuto si trascina il numero su un'altra carta.
import 'package:flutter/material.dart';
import '../../../compendium/domain/compendium_entry.dart';
import '../../../compendium/presentation/entry_icon.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_selection.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../rules/rules.dart';
import 'creation_theme.dart';

/// Quanto tenere premuto prima di trascinare (così la pagina scorre ancora col dito).
const Duration _hold = Duration(milliseconds: 250);

String signedNumber(int n) => n >= 0 ? '+$n' : '−${-n}';

/// Numero in un riquadro (valore libero o trascinato).
class _Number extends StatelessWidget {
  const _Number(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    return Container(
      constraints: const BoxConstraints(minWidth: AtlasLayout.minTouchTarget, minHeight: AtlasLayout.minTouchTarget),
      padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.sm),
      decoration: BoxDecoration(color: creationSoft(p), borderRadius: BorderRadius.circular(AtlasRadius.md), border: Border.all(color: p.border)),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(text, style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold, decoration: TextDecoration.none)),
      ),
    );
  }
}

class CreationFreeValue extends StatelessWidget {
  const CreationFreeValue({super.key, required this.value});

  final int value;

  @override
  Widget build(BuildContext context) => LongPressDraggable<int>(
        key: Key('creation-free-$value'),
        data: value,
        delay: _hold,
        feedback: _Number('$value'),
        childWhenDragging: Opacity(opacity: .4, child: _Number('$value')),
        child: _Number('$value'),
      );
}

class CreationAbilityCard extends StatelessWidget {
  const CreationAbilityCard({super.key, required this.entry, required this.name, required this.base, required this.total, required this.star, required this.onTap, required this.onValue});

  final CompendiumEntry? entry;
  final String name;
  final int? base;
  final int? total;
  final bool star;
  final VoidCallback onTap;

  /// Un numero trascinato qui (se era di un'altra caratteristica, si scambiano).
  final ValueChanged<int> onValue;

  @override
  Widget build(BuildContext context) => DragTarget<int>(
        onWillAcceptWithDetails: (d) => d.data != base,
        onAcceptWithDetails: (d) => onValue(d.data),
        builder: (context, over, _) {
          final card = _card(context, hover: over.isNotEmpty);
          if (base == null) return card;
          return LongPressDraggable<int>(data: base, delay: _hold, feedback: _Number('$base'), childWhenDragging: Opacity(opacity: .4, child: card), child: card);
        },
      );

  Widget _card(BuildContext context, {required bool hover}) {
    final p = context.atlas;
    final sel = p.selection;
    final l10n = context.l10n;
    final score = total ?? base;
    final bonus = base != null && total != null ? total! - base! : 0;
    final title = star ? sel.title : p.textPrimary;
    final small = AtlasText.subtitle.copyWith(color: star ? sel.body : p.textSecondary);
    final from = base == null ? l10n.creationTapToAssign : (bonus > 0 ? l10n.creationScoreFrom(base!, bonus) : '$base');
    return Semantics(
      button: true,
      label: [name, if (score != null) '$score, ${l10n.creationModifier(signedNumber(abilityModifier(score)))}', from, if (star) l10n.creationStarLabel].join(', '),
      excludeSemantics: true,
      child: Material(
        color: star ? Color.alphaBlend(sel.fill(p), p.surface) : p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AtlasRadius.md),
          side: BorderSide(color: hover ? p.gold : (star ? p.primary : p.border), width: hover ? 2 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: AtlasLayout.isPhone(context) ? const EdgeInsets.symmetric(horizontal: AtlasSpacing.sm2, vertical: AtlasSpacing.xs) : const EdgeInsets.all(AtlasSpacing.sm2),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                if (entry != null) ...[EntryIcon(entry: entry!, size: 26), const SizedBox(width: AtlasSpacing.sm)],
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(name, style: AtlasText.body.copyWith(color: title, fontWeight: FontWeight.bold)),
                  ),
                ),
                if (star) Icon(Icons.star, color: p.gold, size: 20),
              ]),
              Row(children: [
                Expanded(child: Text(score == null ? '—' : '$score', style: AtlasText.pageTitle.copyWith(color: title))),
                if (score != null) _Number(signedNumber(abilityModifier(score))),
              ]),
              Text(from, style: small),
            ]),
          ),
        ),
      ),
    );
  }
}
