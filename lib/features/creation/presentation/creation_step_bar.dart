// CREAZIONE GUIDATA — barra dei dieci passi (mockup "crea-*": cerchi numerati uniti da una
// linea). Passo aperto pieno, passi completi con il bordo, un passo con qualcosa da sistemare
// ha il bordo oro e un "!" (30/12/2026). I dieci passi si vedono tutti insieme anche su un
// telefono da 390 px: ogni area toccabile è alta 48 px e larga un decimo della barra (eccezione
// decisa da Yato: si riduce la larghezza, mai l'altezza). Sotto [_cellMin] (telefono da 320 px)
// le aree tornano da 48 e la barra scorre di lato, portando in vista il passo aperto.
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_typography.dart';
import '../domain/creation_steps.dart';

/// Larghezza minima e massima dell'area di un passo quando si vedono tutti e dieci.
const double _cellMin = 34;
const double _cellMax = 80;

/// Diametro del cerchio su telefono e computer.
const double _dotSmall = 28;
const double _dotLarge = 40;

class CreationStepBar extends StatefulWidget {
  const CreationStepBar({super.key, required this.current, required this.done, required this.onOpen, this.problems = const {}});

  final CreationStep current;
  final Set<CreationStep> done;

  /// Passi con una scelta da rifare (doppioni).
  final Set<CreationStep> problems;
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

  void _center(double cell) => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scroll.hasClients) return;
        final m = _scroll.position;
        final target = (widget.current.index * cell - (m.viewportDimension - cell) / 2).clamp(0.0, m.maxScrollExtent);
        if ((m.pixels - target).abs() > 1) _scroll.jumpTo(target);
      });

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final share = c.maxWidth / CreationStep.values.length;
        final cell = share < _cellMin ? AtlasLayout.minTouchTarget : share.clamp(_cellMin, _cellMax);
        _center(cell);
        return Center(
          child: SingleChildScrollView(
            key: const Key('creation-step-bar'),
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            child: Row(mainAxisSize: MainAxisSize.min, children: [for (final s in CreationStep.values) _step(context, s, cell)]),
          ),
        );
      });

  Widget _step(BuildContext context, CreationStep s, double cell) {
    final p = context.atlas;
    final l10n = context.l10n;
    final open = s == widget.current;
    final done = widget.done.contains(s);
    final problem = widget.problems.contains(s);
    final dot = cell > AtlasLayout.minTouchTarget ? _dotLarge : _dotSmall;
    Widget line(bool shown, bool reached) => Expanded(child: Container(height: 2, color: !shown ? null : (reached ? p.primary : p.border)));
    return Semantics(
      button: true,
      selected: open,
      label: [
        l10n.creationStepLabel(s.index + 1, l10n.creationStepName(s.name)),
        if (problem) l10n.creationStepProblem else if (done) l10n.creationStepDone,
      ].join(', '),
      excludeSemantics: true,
      child: InkWell(
        key: Key('creation-step-${s.index + 1}'),
        onTap: () => widget.onOpen(s),
        child: SizedBox(
          width: cell,
          height: AtlasLayout.minTouchTarget,
          child: Stack(alignment: Alignment.center, children: [
            Row(children: [
              line(s.index > 0, s.index <= widget.current.index),
              SizedBox(width: dot),
              line(s.index < CreationStep.values.length - 1, s.index < widget.current.index),
            ]),
            Container(
              width: dot,
              height: dot,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: open ? p.primary : p.surface,
                border: Border.all(color: problem ? p.gold : (open || done ? p.primary : p.border), width: done || problem ? 2 : 1),
              ),
              child: Text(
                problem && !open ? '!' : '${s.index + 1}',
                textScaler: TextScaler.noScaling, // il numero resta nel cerchio anche col testo grande
                style: AtlasText.subtitle.copyWith(color: open ? p.onPrimary : (problem ? p.gold : p.textPrimary), fontWeight: FontWeight.bold),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
