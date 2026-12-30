// CREAZIONE — "Indietro" e "Avanti"/"Conferma" (disegni "crea-*"), UNICI per tutte le strade:
// sul telefono metà larghezza ciascuno, su tablet e computer a destra; con il testo molto grande
// uno sotto l'altro. [onNext] null = spento (il passo non è completo).
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';

class CreationButtons extends StatelessWidget {
  const CreationButtons({super.key, required this.nextLabel, required this.onNext, this.onBack, this.busy = false, this.color, this.stretch = false});

  /// Colore del pulsante principale (null = oro) e metà larghezza anche su tablet e computer
  /// (Sali di livello, 30/12/2026).
  final Color? color;
  final bool stretch;

  final VoidCallback? onBack;
  final String nextLabel;
  final VoidCallback? onNext;

  /// Salvataggio in corso: il pulsante principale mostra la rotella.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    const size = Size(120, AtlasLayout.minTouchTarget);
    final back = onBack == null
        ? null
        : OutlinedButton(
            key: const Key('creation-back'),
            style: OutlinedButton.styleFrom(minimumSize: size),
            onPressed: busy ? null : onBack,
            child: Text(context.l10n.creationBack),
          );
    final next = FilledButton(
      key: const Key('creation-next'),
      style: FilledButton.styleFrom(minimumSize: size, backgroundColor: color ?? p.gold, foregroundColor: p.readableOn(color ?? p.gold)),
      onPressed: busy ? null : onNext,
      child: busy ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text(nextLabel, textAlign: TextAlign.center),
    );
    return LayoutBuilder(builder: (context, c) {
      if (AtlasLayout.isCramped(c.maxWidth, MediaQuery.textScalerOf(context).scale(1))) {
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [next, if (back != null) ...[const SizedBox(height: AtlasSpacing.sm), back]]);
      }
      final phone = AtlasLayout.formFactor(MediaQuery.sizeOf(context).width) == AtlasFormFactor.phone;
      Widget wrap(Widget w) => phone || stretch ? Expanded(child: w) : w;
      return Row(mainAxisAlignment: MainAxisAlignment.end, children: [
        if (back != null) ...[wrap(back), const SizedBox(width: AtlasSpacing.sm)],
        wrap(next),
      ]);
    });
  }
}
