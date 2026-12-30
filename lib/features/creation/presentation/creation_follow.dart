// CREAZIONE — tiene in vista il riquadro a destra mentre si scorre un elenco lungo (computer, passo
// Incantesimi: la scheda dell'incantesimo toccato, 30/12/2026). [area] è la riga che contiene le
// due colonne: il riquadro non esce mai dal suo fondo. Se è più alto dello schermo resta fermo.
import 'package:flutter/material.dart';

class CreationFollow extends StatefulWidget {
  const CreationFollow({super.key, required this.area, required this.child});

  final GlobalKey area;
  final Widget child;

  @override
  State<CreationFollow> createState() => _CreationFollowState();
}

class _CreationFollowState extends State<CreationFollow> {
  ScrollPosition? _position;
  double _down = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position?.removeListener(_move);
    _position = Scrollable.maybeOf(context)?.position?..addListener(_move);
  }

  @override
  void dispose() {
    _position?.removeListener(_move);
    super.dispose();
  }

  void _move() {
    final area = widget.area.currentContext?.findRenderObject();
    final side = context.findRenderObject();
    final page = Scrollable.maybeOf(context)?.context.findRenderObject();
    if (area is! RenderBox || side is! RenderBox || page is! RenderBox || !area.hasSize || !side.hasSize || !area.attached) return;
    final above = -area.localToGlobal(Offset.zero, ancestor: page).dy;
    final room = area.size.height - side.size.height;
    final down = side.size.height > page.size.height || room <= 0 ? 0.0 : above.clamp(0.0, room);
    if ((down - _down).abs() > .5) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) => Transform.translate(offset: Offset(0, _down), child: widget.child);
}
