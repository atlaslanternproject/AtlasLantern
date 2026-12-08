// Impostazioni → Gameplay → prova di un tiro: opzioni del Motore di base, SOLO in
// modalità sviluppatore (08/12/2026; regola "prima lo prova il proprietario, poi
// lo vedono tutti"):
// - Normale / Vantaggio / Svantaggio (lib/rules/advantage.dart);
// - CD facoltativa con − e + (nessuna, 5–30: lib/rules/outcome.dart);
// - CD nascosta, come la potrà scegliere il DM nella campagna (v2);
// - condizioni di chi tira (roll_conditions_dev.dart), dal compendio.
// Aree toccabili da 48 px, testi nelle traduzioni, colori dal tema.
import 'package:flutter/material.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../rules/advantage.dart';
import '../../../../../rules/conditions.dart';
import '../../../../../rules/outcome.dart';
import 'roll_conditions_dev.dart';

/// Opzioni scelte (immutabili).
class RollEngineOptions {
  const RollEngineOptions({this.mode = RollMode.normal, this.dc, this.dcHidden = false, this.conditions = const {}});
  final RollMode mode;
  final int? dc;
  final bool dcHidden;
  final Set<Condition> conditions;

  RollEngineOptions copyWith({RollMode? mode, int? Function()? dc, bool? dcHidden, Set<Condition>? conditions}) =>
      RollEngineOptions(
        mode: mode ?? this.mode,
        dc: dc != null ? dc() : this.dc,
        dcHidden: dcHidden ?? this.dcHidden,
        conditions: conditions ?? this.conditions,
      );
}

/// Passo della CD con − e + (se si vuole un passo diverso: cambiare qui).
const int _dcStep = 1;

class RollEngineDevOptions extends StatelessWidget {
  const RollEngineDevOptions({super.key, required this.value, required this.onChanged});

  final RollEngineOptions value;
  final ValueChanged<RollEngineOptions> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dc = value.dc;
    // − da "nessuna" non fa nulla; da 5 torna a "nessuna". + da "nessuna" parte da 10.
    final down = dc == null ? null : () => onChanged(value.copyWith(dc: () => dc - _dcStep < minDc ? null : dc - _dcStep));
    final up = dc != null && dc >= maxDc ? null : () => onChanged(value.copyWith(dc: () => dc == null ? 10 : dc + _dcStep));
    Widget step(String tooltip, IconData icon, VoidCallback? onPressed) => IconButton.outlined(
          tooltip: tooltip,
          onPressed: onPressed,
          icon: Icon(icon),
          color: context.atlas.primary,
          style: IconButton.styleFrom(minimumSize: const Size.square(AtlasLayout.minTouchTarget)),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(l10n.rollDevTitle, style: AtlasText.optionTitle.copyWith(color: context.atlas.gold)),
      const SizedBox(height: AtlasSpacing.sm),
      SegmentedButton<RollMode>(
        style: SegmentedButton.styleFrom(minimumSize: const Size(0, AtlasLayout.minTouchTarget)),
        segments: [
          ButtonSegment(value: RollMode.normal, label: Text(l10n.rollModeNormal)),
          ButtonSegment(value: RollMode.advantage, label: Text(l10n.rollModeAdvantageShort)),
          ButtonSegment(value: RollMode.disadvantage, label: Text(l10n.rollModeDisadvantageShort)),
        ],
        selected: {value.mode},
        onSelectionChanged: (s) => onChanged(value.copyWith(mode: s.first)),
      ),
      const SizedBox(height: AtlasSpacing.sm),
      Row(children: [
        Expanded(
          child: Text(l10n.rollDc, style: AtlasText.lead.copyWith(color: context.atlas.textPrimary)),
        ),
        step(l10n.rollDcDown, Icons.remove, down),
        SizedBox(
          width: AtlasLayout.minTouchTarget * 2,
          child: Text(dc == null ? l10n.rollDcNone : '$dc',
              textAlign: TextAlign.center,
              style: AtlasText.sectionTitle.copyWith(color: context.atlas.textPrimary)),
        ),
        step(l10n.rollDcUp, Icons.add, up),
      ]),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(l10n.rollDcHidden),
        subtitle: Text(l10n.rollDcHiddenSubtitle),
        value: value.dcHidden,
        onChanged: dc == null ? null : (v) => onChanged(value.copyWith(dcHidden: v)),
      ),
      RollConditionsDev(
        selected: value.conditions,
        onChanged: (c) => onChanged(value.copyWith(conditions: c)),
      ),
    ]);
  }
}
