// CREAZIONE E SCHEDA — le due parti della seconda pagina della scheda 2014, UNICHE per i passi 8 e 9
// e per la linguetta Storia (30/12/2026): [StoryNameCard] (nome, riassunto e sei caselle) e
// [StoryTraitFrames] (Tratti, Ideali, Legami e Difetti, due per riga). [field] disegna un campo.
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';

/// Le sei caselle, nell'ordine del disegno.
const List<String> storyShortFields = ['age', 'height', 'weight', 'eyes', 'skin', 'hair'];

/// Le quattro cornici del carattere, nell'ordine del disegno.
const List<String> storyTraitFields = ['personality', 'ideals', 'bonds', 'flaws'];

/// Larghezza minima di una casella con il testo normale.
const double _boxMin = 92;

class StoryNameCard extends StatelessWidget {
  const StoryNameCard({super.key, required this.name, required this.who, required this.field});

  final String name;
  final String who;
  final Widget Function(String id) field;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    return Container(
      padding: const EdgeInsets.all(AtlasSpacing.sm2),
      decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(AtlasRadius.md), border: Border.all(color: p.gold)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(name.isEmpty ? context.l10n.creationNoName : name, textAlign: TextAlign.center, style: AtlasText.cardTitle.copyWith(color: p.gold).withTitleFont(context)),
        if (who.isNotEmpty) Text(who, textAlign: TextAlign.center, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
        const SizedBox(height: AtlasSpacing.sm2),
        LayoutBuilder(builder: (context, c) {
          final columns = (c.maxWidth / (_boxMin * MediaQuery.textScalerOf(context).scale(1))).floor().clamp(1, 3);
          final width = (c.maxWidth - AtlasSpacing.sm * (columns - 1)) / columns;
          return Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.sm, children: [
            for (final id in storyShortFields) SizedBox(width: width, child: field(id)),
          ]);
        }),
      ]),
    );
  }
}

class StoryTraitFrames extends StatelessWidget {
  const StoryTraitFrames({super.key, required this.field, required this.space});

  final Widget Function(String id) field;

  /// Spazio fra le due righe.
  final double space;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final columns = AtlasLayout.isCramped(c.maxWidth, MediaQuery.textScalerOf(context).scale(1)) ? 1 : 2;
        final width = (c.maxWidth - AtlasSpacing.md * (columns - 1)) / columns;
        return Wrap(spacing: AtlasSpacing.md, runSpacing: space, children: [
          for (final id in storyTraitFields) SizedBox(width: width, child: field(id)),
        ]);
      });
}
