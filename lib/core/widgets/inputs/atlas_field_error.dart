// Errore SOTTO un campo di testo (08/12/2026): stesso aspetto per tutti i campi
// (AtlasTextField, AtlasPasswordField). Colore dell'errore dal tema (segue il
// daltonismo), bordo dello stesso colore, testo che va a capo.
// Se l'errore dei campi va cambiato: cambiarlo qui.
import 'package:flutter/material.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';

InputDecoration atlasFieldErrorDecoration(BuildContext context, String? errorText) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AtlasRadius.md),
    borderSide: BorderSide(color: context.atlas.error, width: 1.5),
  );
  return InputDecoration(
    errorText: errorText,
    errorMaxLines: 3,
    errorStyle: TextStyle(color: context.atlas.error),
    errorBorder: border,
    focusedErrorBorder: border,
  );
}
