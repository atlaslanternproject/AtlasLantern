// Campo di testo comune dell'app: stile dai token del tema (colori, angoli).
// [maxLength] facoltativo: mostra il contatore dei caratteri (es. username).
// [errorText]: errore mostrato SOTTO questo campo (null = nessuno), colori dal tema.
// [autofillHints]: dice al browser/telefono cosa contiene il campo (es. username nuovo),
// così l'autocompletamento non mette la password nel campo sbagliato (08/12/2026).
// [inputFormatters] e [onSubmitted] (F5.3, 22/12/2026): solo cifre nei campi numerici e
// "Invio" che conferma; senza, il campo è identico a prima.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
import 'atlas_field_error.dart';
class AtlasTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String hintText;
  final IconData? prefixIcon;
  final TextInputType keyboardType;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final int? maxLength; // limite di caratteri (con contatore); null = nessuno
  final String? errorText;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onSubmitted;
  const AtlasTextField({
    super.key,
    this.controller,
    required this.hintText,
    this.prefixIcon,
    this.keyboardType = TextInputType.text,
    this.enabled = true,
    this.onChanged,
    this.maxLength,
    this.errorText,
    this.autofillHints,
    this.inputFormatters,
    this.onSubmitted,
  });
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      enabled: enabled,
      onChanged: onChanged,
      maxLength: maxLength,
      autofillHints: autofillHints,
      inputFormatters: inputFormatters,
      onSubmitted: onSubmitted,
      style: TextStyle(
        color: context.atlas.textPrimary,
      ),
      decoration: atlasFieldErrorDecoration(context, errorText).copyWith(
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