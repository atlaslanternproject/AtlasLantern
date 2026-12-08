// COMPENDIO — aspetto della carta aperta (Q11-3): le carte scorrono (PageView, una
// per voce, costruite solo quando servono), sotto le azioni e i pulsanti ‹ Chiudi ›.
// Logica (scorrimento, voci aperte) in entry_viewer.dart. Misure dal tema e da
// atlas_layout (larghezza massima della carta = quella dei moduli).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_school_colors.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/widgets/feedback/coming_soon.dart';
import '../../domain/compendium_entry.dart';
import '../../providers/compendium_choices_providers.dart';
import '../entry_view.dart';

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
  });

  final PageController pages;
  final List<CompendiumEntry> entries;
  final int index;
  final ValueChanged<int> onPage;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final light = Theme.of(context).brightness == Brightness.light;
    final current = entries[index];
    final favorite = ref.watch(compendiumChoicesProvider.select((c) => c.favorites.contains(current.id)));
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
                      final frame = schoolColor(e.data['school'], light: light) ?? p.border;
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
                            child: EntryView(entry: e),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.md),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          key: const Key('viewer-add'),
                          onPressed: () => showComingSoon(context, message: l10n.compAddToCharacterSoon),
                          icon: const Icon(Icons.person_add_alt),
                          label: Text(l10n.compAddToCharacter),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget),
                            backgroundColor: p.primary,
                            foregroundColor: p.onPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AtlasSpacing.sm),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('viewer-favorite'),
                          onPressed: () =>
                              ref.read(compendiumChoicesProvider.notifier).toggleFavorite(current.id),
                          icon: Icon(favorite ? Icons.star : Icons.star_border, color: p.gold),
                          label: Text(favorite ? l10n.compFavoriteOn : l10n.compFavorite),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget),
                            foregroundColor: p.textPrimary,
                            side: BorderSide(color: p.gold),
                          ),
                        ),
                      ),
                    ],
                  ),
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
