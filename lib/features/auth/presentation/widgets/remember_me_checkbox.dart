// Casella "Rimani connesso": unico componente usato da login e registrazione.
// Aspetto identico a quello che c'era nel login; colori dai token del tema.
// Il valore si salva con RememberMeStorage prima di accedere/registrarsi.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';

class RememberMeCheckbox extends StatelessWidget {
  const RememberMeCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Checkbox(
          value: value,
          onChanged: (newValue) => onChanged(newValue ?? false),
        ),
        // Va a capo se non ci sta (testo grande, schermi stretti).
        Expanded(
          child: Text(
            context.l10n.authStaySignedIn,
            style: TextStyle(
              color: context.atlas.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
