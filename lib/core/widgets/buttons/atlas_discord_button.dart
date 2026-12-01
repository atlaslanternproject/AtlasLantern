// Pulsante "Accedi con Discord". Il login Discord non c'è ancora: senza onPressed
// mostra "Funzionalità in arrivo" (componente unico coming_soon.dart).
// Testo da spostare nei file di traduzione nel sotto-passo 9.
import 'package:flutter/material.dart';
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
      text: "Accedi con Discord",
      icon: Image.asset(
        'assets/icons/discord.png',
        width: 22,
        height: 22,
      ),
      onPressed: onPressed ?? () => showComingSoon(context),
    );
  }
}
