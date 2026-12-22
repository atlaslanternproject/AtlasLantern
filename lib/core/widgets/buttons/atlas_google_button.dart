// Pulsante "Accedi con Google": il pulsante principale con il logo di Google.
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../icons/atlas_brand_logos.dart';
import 'atlas_primary_button.dart';
class AtlasGoogleButton extends StatelessWidget {
  final VoidCallback? onPressed;
  const AtlasGoogleButton({
    super.key,
    this.onPressed,
  });
  @override
  Widget build(BuildContext context) {
    return AtlasPrimaryButton(
      text: context.l10n.authWithGoogle,
      icon: const AtlasBrandLogo(AtlasBrandLogos.google),
      onPressed: onPressed,
    );
  }
}