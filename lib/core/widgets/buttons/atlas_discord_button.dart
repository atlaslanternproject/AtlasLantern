// Pulsante "Accedi con Discord". Il login Discord non c'è ancora: senza onPressed
// mostra "Funzionalità in arrivo" (componente unico coming_soon.dart).
// Testo nei file di traduzione (authWithDiscord).
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../feedback/coming_soon.dart';
import 'atlas_primary_button.dart';

class AtlasDiscordButton extends StatelessWidget {
  final VoidCallback? onPressed;
  const AtlasDiscordButton({
    super.key,
    this.onPressed,
  });
  @override
  Widget build(BuildContext context) {
    return AtlasPrimaryButton(
      text: context.l10n.authWithDiscord,
      icon: Image.asset(
        'assets/icons/discord.png',
        width: 22,
        height: 22,
      ),
      onPressed: onPressed ?? () => showComingSoon(context),
    );
  }
}
