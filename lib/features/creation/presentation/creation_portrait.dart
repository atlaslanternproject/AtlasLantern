// CREAZIONE — riquadro del ritratto (disegno "crea-aspetto"): la cornice ornata
// (creation_ornate_frame.dart) con l'immagine scelta o l'icona della classe, "Carica un ritratto" /
// "Cambia" / "Togli" (in arrivo finché FeatureFlags.characterPortraitsEnabled è spento) e "Componi
// lo sprite a pezzi", in arrivo finché non ci sono i disegni dei pezzi (30/12/2026).
// L'immagine resta sul dispositivo fino a Conferma (creation_portrait_provider.dart).
// [CreationHeroIcon]: la stessa immagine, tonda, nel Riepilogo. Nessuna immagine creata con l'AI.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/media/atlas_image_viewer.dart';
import '../../../compendium/domain/compendium_entry.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../core/widgets/feedback/coming_soon.dart';
import '../../../core/widgets/icons/atlas_icon.dart';
import '../../characters/presentation/portrait/ornate_portrait.dart';
import '../../characters/providers/portrait_providers.dart';
import '../data/creation_portrait_provider.dart';
import 'creation_detail_card.dart';
import 'creation_ornate_frame.dart';
import 'creation_theme.dart';

class CreationPortrait extends ConsumerWidget {
  const CreationPortrait({super.key, required this.cls});

  final CompendiumEntry? cls;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final jpeg = ref.watch(creationPortraitProvider);
    Future<void> choose() async {
      final portraits = ref.read(creationPortraitProvider.notifier);
      final picked = await ref.read(portraitPickerProvider)(context);
      if (picked == null || await portraits.set(picked) || !context.mounted) return;
      await showAtlasMessage(context, l10n.portraitDeviceFull, icon: Icons.error_outline);
    }

    Widget soon(Key key, String icon, String text) => OutlinedButton.icon(
          key: key,
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget)),
          onPressed: () => showComingSoon(context),
          icon: AtlasIcon(icon),
          label: Text(l10n.creationSoonLabel(text), textAlign: TextAlign.center),
        );
    return CreationCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(
          child: AtlasZoomableImage(
            image: jpeg == null ? null : MemoryImage(jpeg),
            label: l10n.profilePhoto,
            child: CreationOrnateFrame(
              cls: cls,
              portrait: jpeg == null ? null : MemoryImage(jpeg),
              width: AtlasLayout.isPhone(context) ? AtlasLayout.creationFramePhone : AtlasLayout.creationFrameAlone,
            ),
          ),
        ),
        const SizedBox(height: AtlasSpacing.sm),
        if (ref.watch(portraitsEnabledProvider)) ...[
          PortraitButtons(present: jpeg != null, onPick: choose, onRemove: () => ref.read(creationPortraitProvider.notifier).set(null)),
          const SizedBox(height: AtlasSpacing.xs),
          Text(l10n.portraitLocalNote, textAlign: TextAlign.center, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
        ] else
          soon(const Key('creation-portrait'), AtlasIcons.setPortrait, l10n.creationPortrait),
        const SizedBox(height: AtlasSpacing.sm),
        soon(const Key('creation-sprite'), AtlasIcons.comingSoon, l10n.creationSprite),
        const SizedBox(height: AtlasSpacing.sm),
        Text(l10n.creationSpriteHint, textAlign: TextAlign.center, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
      ]),
    );
  }
}

/// Icona della classe nel riquadro del personaggio, o il ritratto della bozza se c'è.
class CreationHeroIcon extends ConsumerWidget {
  const CreationHeroIcon({super.key, required this.cls, required this.size});

  final CompendiumEntry cls;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jpeg = ref.watch(creationPortraitProvider);
    final icon = CreationRoundIcon(entry: cls, size: size);
    return jpeg == null ? icon : RoundPortrait(image: MemoryImage(jpeg), size: size, fallback: icon);
  }
}
