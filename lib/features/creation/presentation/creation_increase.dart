// CREAZIONE — aumenti del background (REG054, mockup "crea-background"): "+2 e +1" oppure
// "+1, +1, +1", poi un riquadro per caratteristica con il numero grande e il nome intero.
// Con "+2 e +1" si tocca un riquadro: il primo tocco dà +2, il secondo (su un'altra) +1;
// toccando di nuovo si toglie; toccando la terza prende il posto del +1. Sul telefono sta in una
// tendina (creation_fold.dart), aperta finché gli aumenti non sono fatti.
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_selection.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import 'creation_ability_card.dart' show signedNumber;
import 'creation_fold.dart';
import 'creation_widgets.dart';

/// Punti da distribuire (REG054): +2 e +1, oppure tre +1.
const int _total = 3;

/// Aumenti dopo il tocco su [ability] nel modo "+2 e +1".
Map<String, int> tapIncrease(Map<String, int> now, String ability) {
  if (now.containsKey(ability)) return {for (final e in now.entries) if (e.key != ability) e.key: e.value};
  final two = [for (final e in now.entries) if (e.value == 2) e.key];
  return two.isEmpty ? {...now, ability: 2} : {two.first: 2, ability: 1};
}

class CreationIncrease extends StatefulWidget {
  const CreationIncrease({super.key, required this.abilities, required this.value, required this.onChanged});

  final List<String> abilities;
  final Map<String, int> value;
  final ValueChanged<Map<String, int>> onChanged;

  @override
  State<CreationIncrease> createState() => _CreationIncreaseState();
}

class _CreationIncreaseState extends State<CreationIncrease> {
  /// "two" = +2 e +1, "three" = +1 a tutte e tre (ricordato anche prima di scegliere le due).
  late String? _mode = widget.value.isEmpty ? null : (widget.value.length == 3 && !widget.value.containsValue(2) ? 'three' : 'two');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final phone = AtlasLayout.isPhone(context);
    final body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (!phone) CreationSectionTitle(l10n.creationIncreaseTitle),
      CreationChips(
        keyPrefix: 'creation-increase',
        options: [CreationOption('two', l10n.creationIncreaseTwo), CreationOption('three', l10n.creationIncreaseThree)],
        selected: [?_mode],
        onChanged: (l) {
          if (l.isEmpty) return; // toccare il modo già scelto non toglie niente
          setState(() => _mode = l.first);
          widget.onChanged(l.first == 'three' ? {for (final a in widget.abilities) a: 1} : const {});
        },
      ),
      if (_mode != null) ...[
        const SizedBox(height: AtlasSpacing.sm),
        if (_mode == 'two') Text(l10n.creationIncreaseTap, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
        const SizedBox(height: AtlasSpacing.xs),
        LayoutBuilder(builder: (context, c) {
          final cramped = AtlasLayout.isCramped(c.maxWidth, MediaQuery.textScalerOf(context).scale(1));
          final n = cramped ? 1 : widget.abilities.length;
          final width = (c.maxWidth - AtlasSpacing.sm * (n - 1)) / n;
          return Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.sm, children: [
            for (final a in widget.abilities) SizedBox(width: width, child: _box(context, a)),
          ]);
        }),
      ],
    ]);
    if (!phone) return body;
    final done = widget.value.values.fold(0, (a, b) => a + b) == _total;
    return Padding(
      padding: const EdgeInsets.only(top: AtlasSpacing.sm),
      child: CreationFold(
        id: 'increase',
        title: l10n.creationIncreaseTitle,
        done: done,
        preview: done ? [for (final e in widget.value.entries) '${l10n.ruleAbilityName(e.key)} ${signedNumber(e.value)}'].join(', ') : l10n.creationToFinish,
        child: body,
      ),
    );
  }

  Widget _box(BuildContext context, String ability) {
    final p = context.atlas;
    final sel = p.selection;
    final n = widget.value[ability] ?? 0;
    final name = context.l10n.ruleAbilityName(ability);
    final number = n == 0 ? '0' : '+$n';
    return Semantics(
      button: true,
      selected: n > 0,
      label: '$name $number',
      excludeSemantics: true,
      child: Material(
        color: n > 0 ? Color.alphaBlend(sel.fill(p), p.surface) : p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AtlasRadius.md),
          side: BorderSide(color: n > 0 ? p.primary : p.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('creation-plus-$ability'),
          onTap: _mode == 'three' ? null : () => widget.onChanged(tapIncrease(widget.value, ability)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.xs, vertical: AtlasSpacing.sm),
            child: Column(children: [
              Text(number, style: AtlasText.sectionTitle.copyWith(color: n > 0 ? sel.title : p.textPrimary)),
              FittedBox(fit: BoxFit.scaleDown, child: Text(name, style: AtlasText.subtitle.copyWith(color: n > 0 ? sel.body : p.textSecondary))),
            ]),
          ),
        ),
      ),
    );
  }
}
