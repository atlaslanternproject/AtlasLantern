import 'package:flutter/material.dart';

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
      onPressed: onPressed,
    );
  }
}