// Pulsante "Accedi con Google": il pulsante principale con il logo di Google.
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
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
      icon: Image.asset(
        'assets/icons/google.png',
        width: 22,
        height: 22,
      ),
      onPressed: onPressed,
    );
  }
}