// CREAZIONE — avviso in oro dei disegni ("crea-riepilogo": triangolo, titolo, spiegazione e
// "Vai"), UNICO per i passi, la Scheda veloce e il Riepilogo (30/12/2026):
// - [CreationNotice]: un avviso qualunque, con o senza pulsante;
// - [CreationProblems]: doppioni e scelte non più ammesse, con cosa cambiare e il pulsante che
//   porta al passo giusto; i doppioni fra competenze fisse sono solo informazioni.
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../domain/creation_steps.dart';
import '../domain/creation_view.dart';
import 'creation_names.dart';

class CreationNotice extends StatelessWidget {
  const CreationNotice({super.key, required this.title, this.body, this.onGo, this.info = false, this.icon});

  final String title;
  final String? body;

  /// Pulsante "Vai" (null = niente pulsante).
  final VoidCallback? onGo;

  /// Solo un'informazione: non c'è niente da sistemare.
  final bool info;

  /// Icona diversa da quella solita (triangolo o informazione).
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final button = onGo == null
        ? null
        : OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size(AtlasLayout.minTouchTarget, AtlasLayout.minTouchTarget)),
            onPressed: onGo,
            child: Text(context.l10n.creationGo),
          );
    return LayoutBuilder(builder: (context, c) {
      final cramped = AtlasLayout.isCramped(c.maxWidth, MediaQuery.textScalerOf(context).scale(1));
      return Container(
        padding: const EdgeInsets.all(AtlasSpacing.sm2),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(AtlasRadius.md),
          border: Border.all(color: info ? p.border : p.gold),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Icon(icon ?? (info ? Icons.info_outline : Icons.warning_amber_rounded), color: info && icon == null ? p.primary : p.gold),
            const SizedBox(width: AtlasSpacing.sm2),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold)),
                if (body != null) Text(body!, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
              ]),
            ),
            if (button != null && !cramped) ...[const SizedBox(width: AtlasSpacing.sm), button],
          ]),
          if (button != null && cramped) ...[const SizedBox(height: AtlasSpacing.sm), button],
        ]),
      );
    });
  }
}

class CreationProblems extends StatelessWidget {
  const CreationProblems({super.key, required this.view, required this.onOpen, this.current});

  final CreationView view;
  final ValueChanged<CreationStep> onOpen;

  /// Passo aperto: per i suoi problemi niente "Vai" (si è già lì). null = Vai per tutti.
  final CreationStep? current;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final names = CreationNames.of(context, view.catalog);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final x in view.problems) ...[
        CreationNotice(
          key: Key('creation-problem-${x.choice.id}-${x.id}'),
          title: x.by == null
              ? l10n.creationProblemGone(names.option(x.choice, x.id))
              : l10n.creationProblemTwice(names.option(x.choice, x.id), names.from(x.by!)),
          body: l10n.creationProblemFix(names.title(x.choice), l10n.creationStepName(x.choice.step.name)),
          onGo: x.choice.step == current ? null : () => onOpen(x.choice.step),
        ),
        const SizedBox(height: AtlasSpacing.sm),
      ],
      for (final (a, b) in view.fixedDuplicates)
        if (current == null || current == a.step || current == b.step) ...[
          CreationNotice(
            key: Key('creation-fixed-${a.id}'),
            info: true,
            title: l10n.creationFixedTwice(names.entry(a.id), names.from(a), names.from(b)),
            body: l10n.creationFixedTwiceHint,
          ),
          const SizedBox(height: AtlasSpacing.sm),
        ],
    ]);
  }
}
