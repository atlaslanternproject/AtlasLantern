// SALI DI LIVELLO — la barra dei quattro passi (disegni "livello-*", 30/12/2026): tratti pieni fino
// al passo aperto; su tablet e computer anche il nome sotto. Non si tocca: si va avanti e indietro
// con i pulsanti, perché ogni passo dipende da quello prima.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';

enum LevelStep { classe, hp, news, conferma }

/// Altezza di un tratto.
const double _bar = 6;

class LevelStepBar extends StatelessWidget {
  const LevelStepBar({super.key, required this.current});

  final LevelStep current;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final names = !AtlasLayout.isPhone(context);
    return Semantics(
      label: l10n.levelStepSpoken(current.index + 1, l10n.levelStepName(current.name)),
      excludeSemantics: true,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final s in LevelStep.values) ...[
          if (s.index > 0) const SizedBox(width: AtlasSpacing.sm),
          Expanded(
            child: Column(children: [
              Container(
                height: _bar,
                decoration: BoxDecoration(color: s.index <= current.index ? p.primary : p.border, borderRadius: BorderRadius.circular(AtlasRadius.sm)),
              ),
              if (names) ...[
                const SizedBox(height: AtlasSpacing.xs),
                Text(
                  l10n.levelStepNumbered(s.index + 1, l10n.levelStepName(s.name)),
                  textAlign: TextAlign.center,
                  style: AtlasText.subtitle.copyWith(color: s == current ? p.textPrimary : p.textSecondary, fontWeight: s == current ? FontWeight.bold : null),
                ),
              ],
            ]),
          ),
        ],
      ]),
    );
  }
}
