// CREAZIONE GUIDATA — barra dei dieci passi (mockup "crea-*": cerchi numerati uniti da una
// linea). Passo aperto pieno, passi completi con il bordo, passi "in arrivo" spenti: toccarli
// dice che arrivano dopo. Ogni cerchio ha un'area toccabile di 48 px; se la barra non ci sta
// (telefono stretto, testo grande) scorre di lato e porta in vista il passo aperto.
// Colori dai token del tema.
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/feedback/coming_soon.dart';
import '../domain/creation_steps.dart';

/// Diametro del cerchio (dentro l'area toccabile di 48 px).
const double _dot = 30;

/// Lunghezza della linea fra due cerchi.
const double _line = 8;

class CreationStepBar extends StatefulWidget {
  const CreationStepBar({super.key, required this.current, required this.done, required this.onOpen});

  final CreationStep current;
  final Set<CreationStep> done;
  final ValueChanged<CreationStep> onOpen;

  @override
  State<CreationStepBar> createState() => _CreationStepBarState();
}

class _CreationStepBarState extends State<CreationStepBar> {
  /// Scorre SOLO la barra (mai la pagina): dopo ogni disegno porta al centro il passo aperto.
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.current;
    final done = widget.done;
    final onOpen = widget.onOpen;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final m = _scroll.position;
      const step = AtlasLayout.minTouchTarget + _line;
      final target = (current.index * step - (m.viewportDimension - AtlasLayout.minTouchTarget) / 2).clamp(0.0, m.maxScrollExtent);
      if ((m.pixels - target).abs() > 1) _scroll.jumpTo(target);
    });
    final p = context.atlas;
    final l10n = context.l10n;
    return SingleChildScrollView(
      key: const Key('creation-step-bar'),
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        for (final s in CreationStep.values) ...[
          if (s.index > 0) Container(width: _line, height: 2, color: s.index <= current.index ? p.primary : p.border),
          Semantics(
            button: true,
            selected: s == current,
            label: l10n.creationStepLabel(s.index + 1, l10n.creationStepName(s.name)),
            excludeSemantics: true,
            child: InkWell(
              key: Key('creation-step-${s.index + 1}'),
              customBorder: const CircleBorder(),
              onTap: () => s.ready ? onOpen(s) : showComingSoon(context, message: l10n.creationStepComing),
              child: SizedBox.square(
                dimension: AtlasLayout.minTouchTarget,
                child: Center(
                  child: Container(
                    width: _dot,
                    height: _dot,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: s == current ? p.primary : p.surface,
                      border: Border.all(color: s == current || done.contains(s) ? p.primary : p.border, width: done.contains(s) ? 2 : 1),
                    ),
                    child: Text(
                      '${s.index + 1}',
                      textScaler: TextScaler.noScaling, // il numero resta nel cerchio anche col testo grande
                      style: AtlasText.subtitle.copyWith(
                        color: s == current ? p.onPrimary : (s.ready ? p.textPrimary : p.textMuted),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ]),
    );
  }
}
