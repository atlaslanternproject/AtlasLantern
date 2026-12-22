// Riquadro di errore UNICO dell'app (tabella di coerenza, approvato il 02/12/2026):
// icona + messaggio che dice il PERCHÉ e COSA FARE (es. "Email o password errate:
// ricontrolla e riprova"), più il CODICE tecnico se c'è (es. auth/...), che serve
// a capire il problema quando l'utente lo comunica.
// [info] = stesso riquadro per un avviso non di errore (es. "Email inviata di nuovo").
// Errori di salvataggio o connessione (09/12/2026, scelta del proprietario): Lucien
// "serio" al posto dell'icona ([lucien], vero da solo se il codice parla di rete).
// Colori, spazi e angoli dai token del tema.
import 'package:flutter/material.dart';
import '../../l10n/l10n_extension.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
import '../../theme/atlas_spacing.dart';
import '../../theme/atlas_typography.dart';
import '../mascot/atlas_mascot.dart';
import '../mascot/lucien_mood.dart';

/// Codici tecnici che vogliono dire "problema di connessione".
final RegExp _network = RegExp(r'network|unavailable|deadline|timeout|offline');

/// Misura di Lucien nel riquadro (se troppo grande: cambiare qui).
const double _lucienSize = 56;

class AtlasErrorBox extends StatelessWidget {
  const AtlasErrorBox({super.key, required this.message, this.code, this.info = false, this.lucien});

  /// Perché + cosa fare, dai file di traduzione.
  final String message;

  /// Codice tecnico (es. auth/invalid-credential); null = nessuno.
  final String? code;

  final bool info;

  /// Lucien serio al posto dell'icona; null = da solo (sì per i codici di rete).
  final bool? lucien;

  bool get _showLucien => !info && (lucien ?? (code != null && _network.hasMatch(code!)));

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
            if (_showLucien)
              const AtlasMascot(key: Key('error-lucien'), mood: LucienMoods.important, size: _lucienSize)
            else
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
