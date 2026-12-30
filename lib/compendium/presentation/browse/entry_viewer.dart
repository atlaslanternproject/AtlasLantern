// COMPENDIO — CARTA APERTA a schermo intero (Q11-3, mockup CartaAperta/Incantesimi):
// - si apre girandosi (340 ms; con "Riduci animazioni" compare e basta);
// - si scorre a destra e sinistra per la voce dopo o prima, anche con ‹ ›;
// - contenuto: la scheda unica della voce (entry_view.dart: dati, testo, livelli
//   superiori, "cambiato rispetto al 2014" se c'è) dentro la cornice della scuola;
// - azioni: "Aggiungi al personaggio" (in arrivo finché non ci sono i personaggi) e
//   Preferito (★, salvato con le scelte del compendio).
// Ogni voce mostrata conta come "aperta": esce da NEW e va negli aperti di recente.
// Ospite (22/12/2026): non si registra niente (né recenti né traguardi).
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/achievements/domain/achievement.dart';
import '../../../features/achievements/provider/achievements_provider.dart';
import '../../../features/auth/providers/guest_provider.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../domain/compendium_entry.dart';
import '../../providers/compendium_choices_providers.dart';
import 'entry_viewer_page.dart';

/// Durata del giro della carta (mockup: 340 ms).
const Duration entryFlip = Duration(milliseconds: 340);

/// Apre la carta [index] di [entries] a schermo intero. [focus] (ricerca ovunque, 28/12/2026):
/// parte del testo di una classe da aprire subito (class_text.dart), solo per quella carta.
Future<void> openEntryViewer(BuildContext context, List<CompendiumEntry> entries, int index, {String? focus, Widget Function(CompendiumEntry entry)? extra}) {
  final still = MediaQuery.disableAnimationsOf(context);
  return Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: context.atlas.scrim,
      barrierDismissible: true,
      transitionDuration: still ? Duration.zero : entryFlip,
      reverseTransitionDuration: still ? Duration.zero : const Duration(milliseconds: 200),
      pageBuilder: (_, _, _) => EntryViewer(entries: entries, initial: index, focus: focus, extra: extra),
      transitionsBuilder: (_, a, _, child) {
        final t = Curves.easeOutCubic.transform(a.value);
        return Opacity(
          opacity: t,
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0011)
              ..rotateY((1 - t) * -70 * math.pi / 180)
              ..scaleByDouble(0.6 + 0.4 * t, 0.6 + 0.4 * t, 1, 1),
            child: child,
          ),
        );
      },
    ),
  );
}

class EntryViewer extends ConsumerStatefulWidget {
  const EntryViewer({super.key, required this.entries, required this.initial, this.focus, this.extra});

  final List<CompendiumEntry> entries;
  final int initial;
  final String? focus;

  /// Pulsanti in più sotto la carta (es. "Togli" quando si apre dalla scheda).
  final Widget Function(CompendiumEntry entry)? extra;

  @override
  ConsumerState<EntryViewer> createState() => _EntryViewerState();
}

class _EntryViewerState extends ConsumerState<EntryViewer> {
  late final PageController _pages = PageController(initialPage: widget.initial);
  late int _index = widget.initial;

  @override
  void initState() {
    super.initState();
    _opened(widget.initial);
  }

  void _opened(int i) => Future.microtask(() async {
        if (!mounted || ref.read(isGuestProvider)) return;
        await ref.read(compendiumHistoryProvider.notifier).open(widget.entries[i]);
        // Traguardo "Topo di biblioteca" (Q11-6): voci diverse aperte almeno 50 volte.
        if (ref.read(compendiumHistoryProvider).opened.length >= Achievement.bookworm.goal) {
          await ref.read(achievementsProvider.notifier).unlock(Achievement.bookworm);
        }
      });

  void _go(int delta) {
    final next = _index + delta;
    if (next < 0 || next >= widget.entries.length) return;
    final still = MediaQuery.disableAnimationsOf(context);
    still
        ? _pages.jumpToPage(next)
        : _pages.animateToPage(next, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EntryViewerPage(
    pages: _pages,
    entries: widget.entries,
    index: _index,
    extra: widget.extra,
    focus: (i) => i == widget.initial ? widget.focus : null,
    onPage: (i) {
      setState(() => _index = i);
      _opened(i);
    },
    onPrev: _index > 0 ? () => _go(-1) : null,
    onNext: _index < widget.entries.length - 1 ? () => _go(1) : null,
  );
}
