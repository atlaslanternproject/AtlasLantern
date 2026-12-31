// SCHEDA, STATO DI GIOCO — la riga di un uso senza una riga propria nei Privilegi (31/12/2026): suppliche
// e incantesimi della specie una volta al giorno (di solito li scala "Lancia").
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../domain/state/sheet_uses.dart';
import '../../../providers/sheet_providers.dart';
import 'use_names.dart';

class UseRow extends ConsumerWidget {
  const UseRow({super.key, required this.use, required this.controls});

  final SheetUse use;
  final Widget controls;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.atlas;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AtlasSpacing.xs),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(useName(context, ref.watch(sheetCatalogProvider), use), style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold, height: 1.2)),
            Text(useDetail(context, use), style: AtlasText.subtitle.copyWith(color: p.textSecondary, height: 1.2)),
          ]),
        ),
        controls,
      ]),
    );
  }
}
