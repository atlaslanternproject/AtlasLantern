// AtlasLoader: animazione di caricamento UNICA dell'app (approvata il 03/12/2026).
// Si usa ovunque si aspetta qualcosa (avvio, pagine, pulsanti), al posto delle
// rotelline: simbolo di Atlas con le punte e la fiamma che si accendono
// (regole in atlas_loader_look.dart). Niente barra sotto.
// - [progress]: avanzamento 0–1 se noto, null se non noto;
// - [finished]: true quando il caricamento è finito (tutto acceso);
// - compare solo se l'attesa dura più di [delay] (circa mezzo secondo): le attese
//   brevi non fanno lampeggiare niente;
// - "Riduci animazioni" (Aspetto o dispositivo) arriva da MediaQuery (app.dart).
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../l10n/l10n_extension.dart';
import 'atlas_brand.dart';
import 'atlas_loader_look.dart';

class AtlasLoader extends StatefulWidget {
  const AtlasLoader({
    super.key,
    this.size = 96,
    this.progress,
    this.finished = false,
    this.delay = defaultDelay,
  });

  /// Attesa prima di comparire (decisione: circa 0,5 secondi).
  static const Duration defaultDelay = Duration(milliseconds: 500);

  final double size;
  final double? progress;
  final bool finished;
  final Duration delay;

  @override
  State<AtlasLoader> createState() => _AtlasLoaderState();
}

class _AtlasLoaderState extends State<AtlasLoader> with SingleTickerProviderStateMixin {
  // Creato solo quando il caricatore compare (08/12/2026: se spariva prima del ritardo,
  // chiudendo si creava qui e dava errore).
  Ticker? _ticker;
  Timer? _timer;
  bool _visible = false;
  double _seconds = 0;

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _show();
    } else {
      _timer = Timer(widget.delay, _show);
    }
  }

  void _show() {
    if (!mounted) return;
    setState(() => _visible = true);
    _ticker = createTicker((elapsed) {
      setState(() => _seconds = elapsed.inMicroseconds / 1e6);
    })..start();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ticker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return SizedBox.square(dimension: widget.size);
    final look = loaderLook(
      progress: widget.progress,
      seconds: _seconds,
      reduceMotion: MediaQuery.disableAnimationsOf(context),
      finished: widget.finished,
    );
    return Semantics(
      label: context.l10n.commonLoading,
      liveRegion: true,
      child: AtlasEmblem(size: widget.size, look: look),
    );
  }
}
