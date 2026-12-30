// RIGA CHIUSA che si apre al tocco (mockup 28/12/2026, regola 1 di Yato: "parti lunghe in
// tendine"), UNICA per privilegi, suppliche e gruppi di voci. Chiusa: segno a sinistra
// (es. il livello in un cerchio), titolo e una riga di anteprima con "…"; aperta: il contenuto
// sotto, con il bordo evidenziato. Alta almeno 48 px (area toccabile). Con "Riduci animazioni"
// si apre subito, senza scorrere. [flagged] (30/12/2026): bordo oro, c'è ancora una scelta da
// fare lì dentro; [flat] (30/12/2026): senza riquadro, per le righe dentro una card; se [initiallyOpen] diventa vero dopo, la riga si apre. Colori, raggi e spazi dai token del tema.
import 'package:flutter/material.dart';
import '../../theme/atlas_layout.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
import '../../theme/atlas_spacing.dart';
import '../../theme/atlas_typography.dart';

/// Durata dell'apertura (se è troppo lenta: cambiare qui).
const Duration _openTime = Duration(milliseconds: 200);

class AtlasFoldRow extends StatefulWidget {
  const AtlasFoldRow({super.key, required this.title, required this.child, this.preview, this.leading, this.initiallyOpen = false, this.flagged = false, this.flat = false, this.badge});

  final String title;

  /// Riga grigia sotto il titolo, solo da chiusa (null = niente).
  final String? preview;
  final Widget? leading;
  final Widget child;
  final bool initiallyOpen;

  /// C'è qualcosa da completare: bordo oro.
  final bool flagged;

  /// Senza fondo, bordo e margini ai lati: la riga sta già dentro una card.
  final bool flat;

  /// Segno a destra del titolo, prima della freccia (es. "1 di 2"); null = niente.
  final Widget? badge;

  @override
  State<AtlasFoldRow> createState() => _AtlasFoldRowState();
}

class _AtlasFoldRowState extends State<AtlasFoldRow> {
  late bool _open = widget.initiallyOpen;

  @override
  void didUpdateWidget(AtlasFoldRow old) {
    super.didUpdateWidget(old);
    if (widget.initiallyOpen && !old.initiallyOpen) _open = true;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final side = widget.flat ? 0.0 : AtlasSpacing.md;
    final still = MediaQuery.disableAnimationsOf(context);
    final content = !_open
        ? const SizedBox(width: double.infinity)
        : Padding(
            padding: EdgeInsets.fromLTRB(side, 0, side, AtlasSpacing.md),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Divider(height: AtlasSpacing.md, color: p.border),
              widget.child,
            ]),
          );
    return Material(
      type: widget.flat ? MaterialType.transparency : MaterialType.canvas,
      color: widget.flat ? null : p.surface,
      shape: widget.flat ? null : RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AtlasRadius.md),
        side: BorderSide(color: widget.flagged ? p.gold : (_open ? p.primary : p.border)),
      ),
      clipBehavior: widget.flat ? Clip.none : Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(
          button: true,
          expanded: _open,
          child: InkWell(
            onTap: () => setState(() => _open = !_open),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: side, vertical: widget.flat ? AtlasSpacing.xs : AtlasSpacing.sm),
                child: Row(children: [
                  if (widget.leading != null) ...[widget.leading!, const SizedBox(width: AtlasSpacing.sm2)],
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(widget.title, style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold)),
                      if (!_open && widget.preview != null && widget.preview!.isNotEmpty)
                        Text(
                          widget.preview!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AtlasText.subtitle.copyWith(color: p.textSecondary),
                        ),
                    ]),
                  ),
                  if (widget.badge != null) ...[const SizedBox(width: AtlasSpacing.sm), widget.badge!, const SizedBox(width: AtlasSpacing.xs)],
                  Icon(_open ? Icons.expand_less : Icons.expand_more, color: p.textMuted),
                ]),
              ),
            ),
          ),
        ),
        // Con "Riduci animazioni" niente AnimatedSize (a durata zero dà errore in Flutter).
        if (still)
          content
        else
          AnimatedSize(duration: _openTime, alignment: Alignment.topCenter, child: content),
      ]),
    );
  }
}

/// Segno del livello in un cerchio ("3°"), per le righe dei privilegi.
class AtlasLevelBadge extends StatelessWidget {
  const AtlasLevelBadge(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: p.primary, width: 1.5)),
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.all(AtlasSpacing.xs),
          child: Text(label, style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}
