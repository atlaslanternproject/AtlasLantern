// Riquadro di errore UNICO dell'app (tabella di coerenza, approvato il 02/12/2026):
// icona + messaggio che dice il PERCHÉ e COSA FARE (es. "Email o password errate:
// ricontrolla e riprova"), più il CODICE tecnico se c'è (es. auth/...), che serve
// a capire il problema quando l'utente lo comunica.
// [info] = stesso riquadro per un avviso non di errore (es. "Email inviata di nuovo").
// Colori, spazi e angoli dai token del tema.
import 'package:flutter/material.dart';
import '../../l10n/l10n_extension.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
import '../../theme/atlas_spacing.dart';
import '../../theme/atlas_typography.dart';

class AtlasErrorBox extends StatelessWidget {
  const AtlasErrorBox({super.key, required this.message, this.code, this.info = false});

  /// Perché + cosa fare, dai file di traduzione.
  final String message;

  /// Codice tecnico (es. auth/invalid-credential); null = nessuno.
  final String? code;

  final bool info;

  @override
  Widget build(BuildContext context) {
    final accent = info ? context.atlas.primary : context.atlas.error;
    final base = info ? context.atlas.primary : context.atlas.errorBase;
    return Semantics(
      liveRegion: true, // letto subito dai lettori di schermo
      child: Container(
        padding: const EdgeInsets.all(AtlasSpacing.sm2),
        decoration: BoxDecoration(
          color: base.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AtlasRadius.md),
          border: Border.all(color: accent.withValues(alpha: 0.40)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(info ? Icons.info_outline : Icons.warning_amber_rounded, color: accent),
            const SizedBox(width: AtlasSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(message, style: TextStyle(color: context.atlas.textPrimary)),
                  if (code != null) ...[
                    const SizedBox(height: AtlasSpacing.xs),
                    SelectableText(
                      context.l10n.commonErrorCode(code!),
                      style: AtlasText.caption.copyWith(color: context.atlas.textMuted),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
