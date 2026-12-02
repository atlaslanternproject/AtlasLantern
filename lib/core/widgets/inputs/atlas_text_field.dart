// Campo di testo comune dell'app: stile dai token del tema (colori, angoli).
// [maxLength] facoltativo: mostra il contatore dei caratteri (es. username).
import 'package:flutter/material.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
class AtlasTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String hintText;
  final IconData? prefixIcon;
  final TextInputType keyboardType;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final int? maxLength; // limite di caratteri (con contatore); null = nessuno
  const AtlasTextField({
    super.key,
    this.controller,
    required this.hintText,
    this.prefixIcon,
    this.keyboardType = TextInputType.text,
    this.enabled = true,
    this.onChanged,
    this.maxLength,
  });
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      enabled: enabled,
      onChanged: onChanged,
      maxLength: maxLength,
      style: TextStyle(
        color: context.atlas.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          color: context.atlas.textMuted,
        ),
        prefixIcon: prefixIcon == null
            ? null
            : Icon(
                prefixIcon,
                color: context.atlas.textMuted,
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