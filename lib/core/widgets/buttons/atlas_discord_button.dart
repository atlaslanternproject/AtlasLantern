// Pulsante "Accedi con Discord". Senza onPressed mostra "Funzionalità in arrivo"
// (componente unico coming_soon.dart): chi lo usa passa onPressed solo quando
// l'accesso con Discord è attivo (discord_start.dart, discordAvailable).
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
      onPressed: onPressed ??
          () => showComingSoon(context, message: context.l10n.accountDiscordComingSoon),
    );
  }
}
