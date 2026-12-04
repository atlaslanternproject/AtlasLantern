// Pulsante principale dell'app (colore principale del tema, alto 56): testo, icona facoltativa, attesa (loading).
// Colori e angoli dai token del tema.
import 'package:flutter/material.dart';
import '../../theme/atlas_spacing.dart';
import '../../theme/atlas_typography.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
import '../brand/atlas_loader.dart';
class AtlasPrimaryButton extends StatelessWidget {
  /// Altezza dei pulsanti grandi (anche quelli accanto, es. "Annulla" in Aspetto).
  static const double height = 56;

  final String text;
  final Widget? icon;
  final VoidCallback? onPressed;
  final bool loading;
  const AtlasPrimaryButton({
  super.key,
  required this.text,
  required this.onPressed,
  this.loading = false,
  this.icon,
  });
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: context.atlas.primary,
          foregroundColor: context.atlas.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              AtlasRadius.md,
            ),
          ),
        ),
        child: loading
            // Attesa: AtlasLoader piccolo (compare dopo mezzo secondo).
            ? const AtlasLoader(size: AtlasSpacing.lg + AtlasSpacing.xs)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    icon!,
                    const SizedBox(width: AtlasSpacing.sm2),
                  ],
                  // Testo lungo o grande (130%, Lexend): si rimpicciolisce invece di sbordare.
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        text,
                        style: AtlasText.button,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}