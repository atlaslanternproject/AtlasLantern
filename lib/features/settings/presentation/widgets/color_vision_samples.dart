// Prova del daltonismo (Impostazioni > Accessibilità, 04/12/2026): una fila di
// campioni dei colori CON SIGNIFICATO, ognuno con il suo simbolo (il colore non è
// mai l'unico segnale). Si disegna dentro l'anteprima, quindi con la tavolozza scelta.
// Oggi: riuscito, errore, avviso, raro/critico (oro), scelta. Tipi di danno, rarità
// e scuole di magia si aggiungono qui quando i loro colori saranno approvati
// (tabella di coerenza, tappa del compendio).
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';

class ColorVisionSamples extends StatelessWidget {
  const ColorVisionSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final samples = [
      (p.success, Icons.check_circle_outline, l10n.colorSampleSuccess),
      (p.error, Icons.error_outline, l10n.colorSampleError),
      (p.warning, Icons.warning_amber_outlined, l10n.colorSampleWarning),
      (p.gold, Icons.star_outline, l10n.colorSampleRare),
      (p.primary, Icons.radio_button_checked, l10n.colorSampleChoice),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AtlasSpacing.sm,
          runSpacing: AtlasSpacing.sm,
          children: [
            for (final (color, icon, label) in samples)
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AtlasSpacing.sm2, vertical: AtlasSpacing.sm),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(AtlasRadius.sm),
                  border: Border.all(color: color, width: 2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: color, size: AtlasSpacing.md + AtlasSpacing.xs),
                    const SizedBox(width: AtlasSpacing.xs),
                    Text(label, style: AtlasText.subtitle.copyWith(color: p.textPrimary)),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: AtlasSpacing.sm),
        Text(l10n.colorSamplesLater, style: AtlasText.caption.copyWith(color: p.textMuted)),
      ],
    );
  }
}
