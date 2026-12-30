// CREAZIONE — il personaggio in un riquadro (30/12/2026):
// - [CreationHeroCard] (disegno "crea-riepilogo"): panorama con l'emblema della classe o il
//   ritratto, nome, specie, classe e background, e i quattro numeri. Riepilogo e Scheda veloce;
// - [CreationFrameCard] (disegni "casuale" e "pronto"): cornice a sinistra, testi e numeri a destra.
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../domain/creation_view.dart';
import 'creation_names.dart';
import 'creation_ornate_frame.dart';
import 'creation_panorama.dart';
import 'creation_portrait.dart';
import 'creation_why.dart';
import 'creation_theme.dart';

class CreationHeroCard extends StatelessWidget {
  const CreationHeroCard({super.key, required this.view});

  final CreationView view;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final name = view.draft.name.trim();
    final who = CreationNames.of(context, view.catalog).who(view);
    return CreationCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (view.cls case final cls?) ...[
          CreationPanorama(scene: CreationScene.castle, emblem: (size) => CreationHeroIcon(cls: cls, size: size)),
          const SizedBox(height: AtlasSpacing.sm),
        ],
        Text(name.isEmpty ? context.l10n.creationNoName : name,
            key: const Key('creation-hero-name'), style: AtlasText.sectionTitle.copyWith(color: p.gold).withTitleFont(context)),
        if (who.isNotEmpty) Text(who, key: const Key('creation-hero-who'), style: AtlasText.body.copyWith(color: p.textSecondary, height: 1.2)),
        const SizedBox(height: AtlasSpacing.sm),
        CreationNumbersRow(view: view),
      ]),
    );
  }
}

class CreationFrameCard extends StatelessWidget {
  const CreationFrameCard({super.key, required this.view, required this.lines, this.gold = false, this.numbers = creationNumberIds});

  final CreationView view;

  /// Testi sopra i numeri.
  final List<Widget> lines;
  final bool gold;
  final List<String> numbers;

  @override
  Widget build(BuildContext context) => CreationCard(
        gold: gold,
        child: LayoutBuilder(builder: (context, c) {
          final info = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            ...lines,
            const SizedBox(height: AtlasSpacing.sm),
            CreationNumbersRow(view: view, only: numbers),
          ]);
          final frame = CreationOrnateFrame(cls: view.cls, width: AtlasLayout.isPhone(context) ? AtlasLayout.creationFramePhone : AtlasLayout.creationFrameLarge);
          if (AtlasLayout.isCramped(c.maxWidth, MediaQuery.textScalerOf(context).scale(1))) {
            return Column(children: [frame, const SizedBox(height: AtlasSpacing.sm), info]);
          }
          return Row(children: [frame, const SizedBox(width: AtlasSpacing.md), Expanded(child: info)]);
        }),
      );
}
