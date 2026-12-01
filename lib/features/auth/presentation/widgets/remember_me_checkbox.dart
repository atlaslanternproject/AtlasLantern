// Casella "Rimani connesso": unico componente usato da login e registrazione.
// Aspetto identico a quello che c'era nel login (colori da portare sui token: Uniformità).
// Il valore si salva con RememberMeStorage prima di accedere/registrarsi.
import 'package:flutter/material.dart';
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
        Text(
          'Rimani connesso',
          style: TextStyle(
            color: context.atlas.textSecondary,
          ),
        ),
      ],
    );
  }
}
