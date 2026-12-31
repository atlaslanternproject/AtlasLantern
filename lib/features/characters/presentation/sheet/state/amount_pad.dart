// SCHEDA, STATO DI GIOCO — "Quanti danni?" (disegno "danni", 31/12/2026): il tastierino comune a danni,
// cure e punti ferita temporanei. Per i danni si può dire il tipo: se il personaggio ha resistenza
// Atlas propone la metà (REG018) e lo scrive; senza tipo conta il numero così com'è. A 0 PF chiede se
// era un colpo critico. Se è concentrato avvisa del tiro che servirà dopo.
import 'package:flutter/material.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_radius.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../../rules/rules.dart';

enum AmountKind { damage, heal, temp, tempOff }

class AmountChoice {
  const AmountChoice(this.amount, {this.critical = false});
  final int amount;
  final bool critical;
}

/// Tipi mostrati subito, oltre a quelli a cui il personaggio resiste (disegno "danni").
const List<Dmg> _common = [Dmg.fire, Dmg.cold, Dmg.poison, Dmg.force];

Future<AmountChoice?> showAmountPad(
  BuildContext context, {
  required AmountKind kind,
  Set<Dmg> resistances = const {},
  String Function(Dmg type)? typeName,
  bool down = false,
  String? Function(int amount)? warning,
}) =>
    showAtlasPopup<AmountChoice>(context, (_) => _AmountPad(kind: kind, resistances: resistances, typeName: typeName, down: down, warning: warning));

class _AmountPad extends StatefulWidget {
  const _AmountPad({required this.kind, required this.resistances, required this.typeName, required this.down, required this.warning});

  final AmountKind kind;
  final Set<Dmg> resistances;
  final String Function(Dmg)? typeName;
  final bool down;
  final String? Function(int)? warning;

  @override
  State<_AmountPad> createState() => _AmountPadState();
}

class _AmountPadState extends State<_AmountPad> {
  int _n = 0;
  Dmg? _type;
  bool _all = false;
  bool _critical = false;

  bool get _damage => widget.kind == AmountKind.damage;

  int get _final => _type == null ? _n : applyDefenses(_n, _type!, DamageDefenses(resistances: widget.resistances)).value;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n, p = context.atlas, amount = _final;
    Widget key(String id, Widget child, String spoken, VoidCallback onTap) => SizedBox(
          width: AtlasLayout.minTouchTarget,
          height: AtlasLayout.minTouchTarget,
          child: Semantics(
            button: true,
            label: spoken,
            excludeSemantics: true,
            child: Material(
              color: p.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.md), side: BorderSide(color: p.border)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(key: Key('pad-$id'), onTap: onTap, child: Center(child: child)),
            ),
          ),
        );
    Widget digit(int d) =>
        key('$d', Text('$d', style: AtlasText.optionTitle.copyWith(color: p.textPrimary)), '$d', () => setState(() => _n = _n * 10 + d > 999 ? _n : _n * 10 + d));
    final types = <Dmg>{...widget.resistances, ..._common, if (_all) ...Dmg.values};
    const gap = SizedBox(height: AtlasSpacing.md);
    return AtlasPopup(
      title: l10n.playAmountTitle(widget.kind.name),
      content: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(liveRegion: true, child: Text('$_n', key: const Key('pad-value'), textAlign: TextAlign.center, style: AtlasText.rollResult.copyWith(color: p.textPrimary))),
        const SizedBox(height: AtlasSpacing.sm),
        for (final row in const [[1, 2, 3, 4, 5], [6, 7, 8, 9, 0]]) ...[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(mainAxisSize: MainAxisSize.min, children: [for (final d in row) Padding(padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.xs / 2), child: digit(d))]),
          ),
          const SizedBox(height: AtlasSpacing.xs),
        ],
        Center(child: key('back', Icon(Icons.backspace_outlined, color: p.textPrimary), l10n.playPadBack, () => setState(() => _n ~/= 10))),
        if (_damage && widget.typeName != null) ...[
          gap,
          Wrap(alignment: WrapAlignment.center, spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.xs, children: [
            for (final t in types)
              ChoiceChip(
                key: Key('pad-type-${t.code}'),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                label: Text(widget.typeName!(t)),
                selected: _type == t,
                onSelected: (on) => setState(() => _type = on ? t : null),
              ),
            if (!_all) TextButton(key: const Key('pad-types-all'), onPressed: () => setState(() => _all = true), child: Text(l10n.playTypesAll)),
          ]),
        ],
        if (amount != _n) ...[gap, AtlasErrorBox(key: const Key('pad-resisted'), message: l10n.playResisted(widget.typeName!(_type!), _n, amount), info: true)],
        if (_damage && widget.down)
          CheckboxListTile(
            key: const Key('pad-critical'),
            contentPadding: EdgeInsets.zero,
            minTileHeight: AtlasLayout.minTouchTarget,
            title: Text(l10n.playCritical, style: AtlasText.body.copyWith(color: p.textPrimary, height: 1.2)),
            value: _critical,
            onChanged: (v) => setState(() => _critical = v!),
          ),
        if (amount > 0) if (widget.warning?.call(amount) case final w?) ...[gap, AtlasErrorBox(key: const Key('pad-warning'), message: w, info: true)],
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.commonCancel)),
        AtlasPopupButton(
          key: const Key('pad-confirm'),
          text: l10n.playAmountConfirm(widget.kind.name, amount),
          destructive: _damage,
          onPressed: _n == 0 ? null : () => Navigator.pop(context, AmountChoice(amount, critical: _critical)),
        ),
      ],
    );
  }
}
