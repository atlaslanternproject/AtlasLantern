// COMPENDIO — aspetto della carta aperta (Q11-3): le carte scorrono (PageView, una
// per voce, costruite solo quando servono), sotto le azioni (entry_viewer_actions.dart)
// e i pulsanti ‹ Chiudi ›.
// Logica (scorrimento, voci aperte) in entry_viewer.dart. Misure dal tema e da
// atlas_layout (larghezza massima della carta = quella dei moduli).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../domain/compendium_entry.dart';
import '../../providers/compendium_providers.dart';
import '../entry_color.dart';
import '../entry_view.dart';
import 'entry_viewer_actions.dart';

/// Opacità del fondo della carta aperta (1 = pieno).
const double _veil = 0.94;

class EntryViewerPage extends ConsumerWidget {
  const EntryViewerPage({
    super.key,
    required this.pages,
    required this.entries,
    required this.index,
    required this.onPage,
    required this.onPrev,
    required this.onNext,
    this.focus,
    this.extra,
  });

  final PageController pages;
  final List<CompendiumEntry> entries;
  final int index;
  final ValueChanged<int> onPage;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  /// Parte del testo da aprire subito nella carta [i] (ricerca ovunque), null = nessuna.
  final String? Function(int i)? focus;

  /// Pulsanti in più sotto la carta (es. "Togli" quando si apre dalla scheda).
  final Widget Function(CompendiumEntry entry)? extra;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final light = Theme.of(context).brightness == Brightness.light;
    final current = entries[index];
    // Nomi delle voci collegate: solo tra quelle visibili a chi guarda (ospite: niente bozze).
    final nameOf = entryNamesIn(ref.watch(visibleCompendiumProvider).value ?? entries,
        Localizations.localeOf(context).languageCode);
    Widget round(Key key, IconData icon, String tip, VoidCallback? tap) => IconButton.outlined(
      key: key,
      tooltip: tip,
      onPressed: tap,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        minimumSize: const Size.square(AtlasLayout.minTouchTarget),
        foregroundColor: p.textPrimary,
        side: BorderSide(color: p.border),
      ),
    );
    return Material(
      // Fondo quasi pieno: la pagina sotto non disturba i pulsanti (cambiare _veil).
      color: p.background.withValues(alpha: _veil),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AtlasLayout.formMaxWidth + 120),
            child: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: pages,
                    itemCount: entries.length,
                    onPageChanged: onPage,
                    itemBuilder: (context, i) {
                      final e = entries[i];
                      final frame = entryColor(e, light: light) ?? p.border;
                      return Padding(
                        padding: const EdgeInsets.all(AtlasSpacing.md),
                        child: Container(
                          decoration: BoxDecoration(
                            color: p.background,
                            borderRadius: BorderRadius.circular(AtlasRadius.lg),
                            border: Border.all(color: frame, width: 3),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(AtlasSpacing.md),
                            child: EntryView(entry: e, nameOf: nameOf, focus: focus?.call(i)),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.md),
                  child: Column(children: [EntryViewerActions(entry: current), ?extra?.call(current)]),
                ),
                Padding(
                  padding: const EdgeInsets.all(AtlasSpacing.md),
                  child: Row(
                    children: [
                      round(const Key('viewer-prev'), Icons.chevron_left, l10n.compPrevious, onPrev),
                      const SizedBox(width: AtlasSpacing.sm),
                      Expanded(
                        child: OutlinedButton(
                          key: const Key('viewer-close'),
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget),
                            foregroundColor: p.textPrimary,
                            backgroundColor: p.raisedSurface,
                            side: BorderSide(color: p.border),
                          ),
                          child: Text(l10n.compCloseSwipe(index + 1, entries.length)),
                        ),
                      ),
                      const SizedBox(width: AtlasSpacing.sm),
                      round(const Key('viewer-next'), Icons.chevron_right, l10n.compNext, onNext),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
