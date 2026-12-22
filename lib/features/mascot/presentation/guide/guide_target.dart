// Guide di Lucien — ELEMENTO DA EVIDENZIARE (09/12/2026, nota del proprietario a Q11-2).
// Si avvolge un pezzo di pagina con GuideTarget(id: 'library-search', child: ...): la
// guida della pagina (guide_overlay.dart) lo trova per nome, scurisce il resto e gli
// mette intorno il riquadro luminoso. Gli id sono scritti nei passi (guide_steps.dart).
// Se un elemento non è evidenziato: controllare che l'id sia uguale nei due posti.
import 'package:flutter/widgets.dart';

/// Elementi evidenziabili presenti adesso sullo schermo (id → chiave).
final Map<String, GlobalKey> _targets = {};

class GuideTarget extends StatefulWidget {
  const GuideTarget({super.key, required this.id, required this.child});

  final String id;
  final Widget child;

  @override
  State<GuideTarget> createState() => _GuideTargetState();
}

class _GuideTargetState extends State<GuideTarget> {
  final _key = GlobalKey();

  @override
  void initState() {
    super.initState();
    _targets[widget.id] = _key;
  }

  @override
  void dispose() {
    if (_targets[widget.id] == _key) _targets.remove(widget.id);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => KeyedSubtree(key: _key, child: widget.child);
}

/// Contesto dell'elemento [id] (null se non è sullo schermo).
BuildContext? guideTargetContext(String id) => _targets[id]?.currentContext;

/// Rettangolo dell'elemento [id] nelle coordinate di [overlay] (null se non c'è).
Rect? guideTargetRect(String id, RenderBox overlay) {
  final box = guideTargetContext(id)?.findRenderObject();
  if (box is! RenderBox || !box.hasSize || !box.attached) return null;
  final topLeft = box.localToGlobal(Offset.zero, ancestor: overlay);
  return topLeft & box.size;
}
