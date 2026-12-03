// Campo password comune con il pulsante "mostra/nascondi".
import 'package:flutter/material.dart';
import '../../l10n/l10n_extension.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
class AtlasPasswordField extends StatefulWidget {
  final TextEditingController? controller;
  /// Se manca: "Password" (authPassword) nella lingua dell'app.
  final String? hintText;
  const AtlasPasswordField({
    super.key,
    this.controller,
    this.hintText,
  });
  @override
  State<AtlasPasswordField> createState() =>
      _AtlasPasswordFieldState();
}
class _AtlasPasswordFieldState
    extends State<AtlasPasswordField> {
  bool _obscure = true;
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: _obscure,
      style: TextStyle(
        color: context.atlas.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: widget.hintText ?? context.l10n.authPassword,
        hintStyle: TextStyle(
          color: context.atlas.textMuted,
        ),
        prefixIcon: Icon(
          Icons.lock_outline,
          color: context.atlas.textMuted,
        ),
        suffixIcon: IconButton(
          // Etichetta per i lettori di schermo (Accessibilità, 03/12/2026).
          tooltip: _obscure ? context.l10n.passwordShow : context.l10n.passwordHide,
          onPressed: () {
            setState(() {
              _obscure = !_obscure;
            });
          },
          icon: Icon(
            _obscure
                ? Icons.visibility_off
                : Icons.visibility,

            color: context.atlas.textMuted,
          ),
        ),
        filled: true,
        fillColor: context.atlas.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            AtlasRadius.md,
          ),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            AtlasRadius.md,
          ),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            AtlasRadius.md,
          ),
          borderSide: BorderSide(
            color: context.atlas.primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}