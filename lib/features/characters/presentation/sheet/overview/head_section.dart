// SCHEDA — la testata (disegno "scheda", 30/12/2026): il ritratto nella cornice ornata (o il simbolo
// della classe) e, accanto e alto uguale, il riquadro dei punti ferita MASSIMI: lì andranno i
// punti ferita attuali e temporanei con − e + (PROPOSTA-STATO-DI-GIOCO.md). Il ritratto si cambia
// da ingranaggio > Modifica (portrait/portrait_editor.dart); qui resta solo l'avviso, con
// "Riprova", se il cambio non è arrivato online.
// Il ritratto si vede solo con FeatureFlags.characterPortraitsEnabled.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/widgets/media/atlas_image_viewer.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../creation/presentation/creation_ornate_frame.dart';
import '../../../domain/character.dart';
import '../../../providers/character_providers.dart';
import '../../../providers/portrait_providers.dart';
import '../../portrait/portrait_editor.dart';
import '../sheet_frame.dart';
import '../sheet_segments.dart';

class HeadSection extends ConsumerWidget {
  const HeadSection({super.key, required this.character, required this.hitPoints, required this.battle, required this.onBattle});

  final Character character;

  /// Il riquadro dei punti ferita (numbers_section.dart).
  final Widget hitPoints;

  /// Vista Battaglia aperta (disegno: Esplora / Battaglia).
  final bool battle;
  final ValueChanged<bool> onBattle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final mode = SheetSegments(
      pill: true,
      keyPrefix: 'sheet-mode',
      options: [('explore', l10n.sheetMode('explore')), ('battle', l10n.sheetMode('battle'))],
      selected: battle ? 'battle' : 'explore',
      onChanged: (v) => onBattle(v == 'battle'),
    );
    const gap = SizedBox(height: AtlasSpacing.sm);
    final plain = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [mode, gap, hitPoints]);
    if (!ref.watch(portraitsEnabledProvider)) return plain;
    final portrait = ref.watch(characterPortraitProvider(character.id));
    final cls = ref.watch(catalogLookupProvider)(character.base.build.classes.firstOrNull?.id ?? '');
    final frame = AtlasZoomableImage(image: portrait, label: context.l10n.profilePhoto, child: CreationOrnateFrame(cls: cls, portrait: portrait, width: SheetFrame.isWide(context) ? AtlasLayout.sheetFrameLarge : AtlasLayout.creationFramePhone));
    return LayoutBuilder(builder: (context, c) {
      // Con il testo molto grande su un telefono stretto il ritratto sta sopra.
      final stacked = AtlasLayout.isCramped(c.maxWidth, MediaQuery.textScalerOf(context).scale(1)) && MediaQuery.textScalerOf(context).scale(1) > 1;
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (stacked) ...[
          Center(child: frame),
          gap,
          plain,
        ] else
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [frame, const SizedBox(width: AtlasSpacing.sm2), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [mode, gap, Expanded(child: hitPoints)]))]),
          ),
        PortraitSendStatus(characterId: character.id),
      ]);
    });
  }
}
