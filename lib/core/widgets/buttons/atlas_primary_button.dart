// Pulsante principale dell'app (colore principale del tema, alto 56): testo, icona facoltativa, attesa (loading).
// Colori e angoli dai token del tema.
import 'package:flutter/material.dart';
import '../../theme/atlas_spacing.dart';
import '../../theme/atlas_typography.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
class AtlasPrimaryButton extends StatelessWidget {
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
      height: 56,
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
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: context.atlas.onPrimary,
                ),
              )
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