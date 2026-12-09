// Etichette toccabili dei luoghi della mappa (Q11-4, 09/12/2026): nome del luogo
// (Cinzel) e, sotto, la pagina che apre (es. "Biblioteca / Compendio"). Ognuna è un
// pulsante con il nome per i lettori di schermo, alto almeno 48 px.
// Con il testo grande (200 %) le etichette non escono dallo schermo e non si
// sovrappongono: _LabelsLayout le tiene dentro e sposta in giù quella che ne tocca
// un'altra. Se due etichette si coprono ancora: aumentare _gap.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../domain/home_place.dart';
import 'home_map_layout.dart';

const double _gap = AtlasSpacing.xs;

class MapLabels extends StatelessWidget {
  const MapLabels({
    super.key,
    required this.fit,
    required this.onTap,
    this.badges = const {},
  });
  final HomeMapFit fit;
  final ValueChanged<HomePlace> onTap;

  /// Luoghi con il segno NEW (es. la Biblioteca con voci nuove).
  final Set<HomePlace> badges;

  @override
  Widget build(BuildContext context) => CustomMultiChildLayout(
    delegate: _LabelsLayout(fit),
    children: [
      for (final p in homePlacesInOrder)
        LayoutId(
          id: p,
          child: MapLabel(
            place: p,
            isNew: badges.contains(p),
            onTap: () => onTap(p),
          ),
        ),
    ],
  );
}

/// Un'etichetta (usata anche dalla prova al 200 %).
class MapLabel extends StatelessWidget {
  const MapLabel({
    super.key,
    required this.place,
    required this.onTap,
    this.isNew = false,
  });
  final HomePlace place;
  final VoidCallback onTap;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final l10n = context.l10n;
    final name = l10n.homePlaceName(place.name);
    final page = l10n.homePlacePage(place.name);
    return Semantics(
      button: true,
      label: l10n.homePlaceSpoken(name, page),
      excludeSemantics: true,
      child: Material(
        key: Key('place-${place.name}'),
        color: p.raisedSurface.withValues(alpha: 0.88),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AtlasRadius.sm),
          side: BorderSide(color: p.primary.withValues(alpha: 0.6)),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AtlasRadius.sm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AtlasLayout.minTouchTarget,
              minWidth: 104,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AtlasSpacing.sm,
                vertical: AtlasSpacing.xs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          name,
                          textAlign: TextAlign.center,
                          style: AtlasText.subtitle
                              .copyWith(
                                fontWeight: FontWeight.w600,
                                color: p.textPrimary,
                              )
                              .withTitleFont(context),
                        ),
                        Text(
                          page,
                          textAlign: TextAlign.center,
                          style: AtlasText.subtitle.copyWith(
                            color: p.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isNew) ...[
                    const SizedBox(width: AtlasSpacing.xs),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AtlasSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: p.errorStrong,
                        borderRadius: BorderRadius.circular(AtlasRadius.sm),
                      ),
                      child: Text(
                        l10n.compNew,
                        style: AtlasText.subtitle.copyWith(
                          color: p.onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LabelsLayout extends MultiChildLayoutDelegate {
  _LabelsLayout(this.fit);
  final HomeMapFit fit;

  @override
  void performLayout(Size size) {
    final placed = <Rect>[];
    for (final p
        in homePlacesInOrder.toList()
          ..sort((a, b) => a.at.dy.compareTo(b.at.dy))) {
      if (!hasChild(p)) continue;
      final s = layoutChild(
        p,
        BoxConstraints.loose(Size(size.width * 0.48, size.height)),
      );
      final at = fit.labelAt(p);
      var r = Rect.fromLTWH(
        (at.dx - s.width / 2).clamp(
          0.0,
          (size.width - s.width).clamp(0.0, double.infinity),
        ),
        at.dy,
        s.width,
        s.height,
      );
      r = _free(r, placed, size);
      placed.add(r);
      positionChild(p, r.topLeft);
    }
  }

  /// Il posto libero più vicino a [r]: lì dov'è, oppure sotto, sopra, a destra o a
  /// sinistra di un'etichetta già messa, sempre dentro la mappa. Se non c'è posto,
  /// sotto tutte le altre.
  static Rect _free(Rect r, List<Rect> placed, Size size) {
    bool ok(Rect c) =>
        c.left >= 0 &&
        c.top >= 0 &&
        c.right <= size.width + 0.5 &&
        c.bottom <= size.height + 0.5 &&
        !placed.any((o) => c.inflate(_gap - 0.01).overlaps(o));
    final options =
        [
          r,
          for (final o in placed) ...[
            r.translate(0, o.bottom + _gap - r.top),
            r.translate(0, o.top - _gap - r.bottom),
            r.translate(o.right + _gap - r.left, 0),
            r.translate(o.left - _gap - r.right, 0),
          ],
        ].where(ok).toList()..sort(
          (x, y) => (x.topLeft - r.topLeft).distance.compareTo(
            (y.topLeft - r.topLeft).distance,
          ),
        );
    if (options.isNotEmpty) return options.first;
    final low = placed.fold<double>(0, (m, o) => o.bottom > m ? o.bottom : m);
    return r.translate(0, low + _gap - r.top);
  }

  @override
  bool shouldRelayout(_LabelsLayout old) =>
      old.fit.scale != fit.scale || old.fit.offset != fit.offset;
}
