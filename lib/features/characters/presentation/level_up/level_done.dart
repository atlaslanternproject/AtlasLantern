// SALI DI LIVELLO — la pagina finale (disegno "livello-fine", 30/12/2026): il ritratto fra i raggi
// della lanterna, "Livello N", i punti ferita guadagnati e le cose nuove, "Torna alla scheda" e
// "Annulla la salita" (character_undo.dart: tocca solo ciò che questa salita ha cambiato).
// Disegno fermo, senza animazioni: va bene su ogni telefono.
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../compendium/presentation/entry_icon.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../../core/widgets/layout/atlas_page_list.dart';
import '../../../creation/domain/creation_catalog.dart';
import '../../../creation/presentation/creation_ability_card.dart' show signedNumber;
import '../../../creation/presentation/creation_fact.dart';
import '../../../creation/presentation/creation_names.dart';
import '../../domain/character.dart';
import '../../domain/sheet/sheet_numbers.dart';
import '../../providers/portrait_providers.dart';
import '../portrait/ornate_portrait.dart';

/// Lato del ritratto e quanto spazio prendono i raggi intorno.
const double _portrait = 150;
const double _rays = 50;

class LevelDone extends ConsumerWidget {
  const LevelDone({super.key, required this.before, required this.after, required this.catalog, required this.onSheet, required this.onUndo});

  final Character before;
  final Character after;
  final CreationCatalog catalog;
  final VoidCallback onSheet;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final names = CreationNames.of(context, catalog);
    final cls = catalog.byId[after.base.build.classes.first.id];
    final icon = SizedBox.square(dimension: _portrait, child: Center(child: cls == null ? null : EntryIcon(entry: cls, size: _portrait * .56)));
    final portrait = ref.watch(characterPortraitProvider(after.id));
    final hpA = sheetNumbers(before, catalog).hp?.value, hpB = sheetNumbers(after, catalog).hp?.value;
    final a = before.base.build, b = after.base.build;
    final old = {...a.spells.cantrips, ...a.spells.prepared, ...a.spells.book};
    final fresh = {
      if (b.classes.first.subclass case final s? when a.classes.first.subclass == null) s,
      for (final f in b.feats.skip(a.feats.length)) f.id,
      for (final s in [...b.spells.cantrips, ...b.spells.prepared, ...b.spells.book]) if (!old.contains(s)) s,
    };
    final size = Size(MediaQuery.sizeOf(context).width < AtlasLayout.minTouchTarget * 6 ? double.infinity : AtlasLayout.minTouchTarget * 5, AtlasLayout.minTouchTarget);
    return AtlasFixedHeaderPage(
      compactOnPhone: true,
      title: after.base.name,
      onBack: onSheet,
      body: AtlasPageList(children: [
        Center(
          child: ExcludeSemantics(
            child: CustomPaint(
              painter: _RaysPainter(p.gold),
              child: Padding(
                padding: const EdgeInsets.all(_rays),
                child: portrait == null ? icon : RoundPortrait(image: portrait, size: _portrait, fallback: icon),
              ),
            ),
          ),
        ),
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(l10n.levelDoneTitle(b.level),
              key: const Key('level-done'), textAlign: TextAlign.center, style: AtlasText.pageTitle.copyWith(color: p.gold).withTitleFont(context)),
        ),
        const SizedBox(height: AtlasSpacing.sm),
        Text(l10n.levelDoneLine(after.base.name), textAlign: TextAlign.center, style: AtlasText.body.copyWith(color: p.textPrimary)),
        const SizedBox(height: AtlasSpacing.md),
        Wrap(alignment: WrapAlignment.center, spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.sm, children: [
          if (hpA != null && hpB != null) CreationFact(l10n.levelDoneHp(signedNumber(hpB - hpA))),
          for (final id in fresh) CreationFact(names.entry(id)),
        ]),
        const SizedBox(height: AtlasSpacing.lg),
        Center(
          child: FilledButton(key: const Key('level-sheet'), style: FilledButton.styleFrom(minimumSize: size), onPressed: onSheet, child: Text(l10n.levelBackToSheet, textAlign: TextAlign.center)),
        ),
        const SizedBox(height: AtlasSpacing.sm),
        Center(
          child: OutlinedButton(key: const Key('level-undo'), style: OutlinedButton.styleFrom(minimumSize: size), onPressed: onUndo, child: Text(l10n.levelUndo, textAlign: TextAlign.center)),
        ),
      ]),
    );
  }
}

/// Due cerchi oro e ventiquattro raggi, lunghi e corti alternati.
class _RaysPainter extends CustomPainter {
  const _RaysPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), r = size.width / 2 - _rays;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.5;
    canvas
      ..drawCircle(c, r + 1, line)
      ..drawCircle(c, r + 9, line);
    for (var i = 0; i < 24; i++) {
      final d = Offset.fromDirection(i * pi / 12);
      canvas.drawLine(c + d * (r + 18), c + d * (r + (i.isEven ? _rays - 4 : 32)), line);
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) => old.color != color;
}
