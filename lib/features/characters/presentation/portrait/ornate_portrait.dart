// PERSONAGGI — come si vede un ritratto (30/12/2026), UNICO per creazione, elenco e scheda:
// - [OrnatePortrait]: l'immagine dentro la cornice ornata (creation_ornate_frame.dart);
// - [RoundPortrait]: tonda con il bordo oro, al posto dell'icona della classe;
// - [PortraitButtons]: "Carica un ritratto", poi "Cambia" e "Togli".
// Se l'immagine non si carica (senza rete, file cancellato) si vede [fallback].
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';

/// Altezza della cornice rispetto alla larghezza (come nei disegni) e spazio fino alla riga interna.
const double ornateFrameRatio = 1.48;
const double ornateFrameInset = 9;

/// Proporzioni dell'interno della cornice (larga 100): sono quelle del ritaglio.
const double ornateFrameAspect = (100 - 2 * ornateFrameInset) / (100 * ornateFrameRatio - 2 * ornateFrameInset);

class OrnatePortrait extends StatelessWidget {
  const OrnatePortrait({super.key, required this.image, required this.fallback, this.scale = 1});

  final ImageProvider image;
  final Widget fallback;

  /// Larghezza della cornice diviso 100: il bordo cresce con lei.
  final double scale;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.all(ornateFrameInset * scale),
        child: ClipRRect(
          borderRadius: BorderRadius.circular((AtlasRadius.lg - ornateFrameInset / 2) * scale),
          child: SizedBox.expand(
            child: Image(image: image, fit: BoxFit.cover, gaplessPlayback: true, errorBuilder: (_, _, _) => Center(child: fallback)),
          ),
        ),
      );
}

class RoundPortrait extends StatelessWidget {
  const RoundPortrait({super.key, required this.image, required this.size, required this.fallback});

  final ImageProvider image;
  final double size;
  final Widget fallback;

  @override
  Widget build(BuildContext context) => Image(
        image: image,
        width: size,
        height: size,
        // Il volto sta di solito in alto: il ritaglio tondo parte da lì.
        alignment: Alignment.topCenter,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        semanticLabel: context.l10n.profilePhoto,
        errorBuilder: (_, _, _) => fallback,
        frameBuilder: (context, child, frame, sync) => frame == null && !sync
            ? fallback
            : Container(
                width: size,
                height: size,
                foregroundDecoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: context.atlas.gold, width: 2)),
                child: ClipOval(child: child),
              ),
      );
}

class PortraitButtons extends StatelessWidget {
  const PortraitButtons({super.key, required this.present, required this.onPick, required this.onRemove});

  /// C'è già un ritratto?
  final bool present;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      OutlinedButton.icon(
        key: const Key('portrait-pick'),
        style: style,
        onPressed: onPick,
        icon: const AtlasIcon(AtlasIcons.setPortrait),
        label: Text(present ? l10n.portraitChange : l10n.creationPortrait, textAlign: TextAlign.center),
      ),
      if (present) ...[
        const SizedBox(height: AtlasSpacing.sm),
        OutlinedButton.icon(
          key: const Key('portrait-remove'),
          style: style,
          onPressed: onRemove,
          icon: const AtlasIcon(AtlasIcons.setTrash),
          label: Text(l10n.portraitRemove, textAlign: TextAlign.center),
        ),
      ],
    ]);
  }
}
