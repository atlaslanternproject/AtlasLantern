// CREAZIONE — l'elenco degli oggetti con la loro icona e le monete (disegni "crea-borsa" e
// "pronto"), UNICO per il passo Equipaggiamento e i Personaggi pronti (30/12/2026).
import 'package:flutter/material.dart';
import '../../../compendium/presentation/entry_icon.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/icons/item_icon.dart';
import '../../../rules/rules.dart';
import 'creation_names.dart';

/// Una riga del contenuto: testo e voce di cui mostrare l'icona (null = icona di riserva).
typedef EquipmentText = ({String text, String? id});

/// Icona della voce [id]; le monete non hanno una voce tra quelle dei passi: c'è solo l'immagine.
Widget equipmentIcon(CreationNames names, String? id, double size) => switch (names.catalog.byId[id]) {
      final e? => EntryIcon(entry: e, size: size),
      _ => ItemIcon(itemId: id ?? '', size: size),
    };

class CreationEquipmentList extends StatelessWidget {
  const CreationEquipmentList({super.key, required this.names, required this.lines, required this.gp, this.checks = false});

  final CreationNames names;
  final List<EquipmentText> lines;
  final int gp;

  /// Una spunta verde a destra di ogni riga.
  final bool checks;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final all = [...lines, if (gp > 0) (text: context.l10n.creationEquipmentGp(gp), id: Coin.gp.code)];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final (i, line) in all.indexed) ...[
        if (i > 0) Divider(height: 1, color: p.border),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AtlasSpacing.sm),
          child: Row(children: [
            equipmentIcon(names, line.id, 28),
            const SizedBox(width: AtlasSpacing.sm2),
            Expanded(child: Text(line.text, style: AtlasText.body.copyWith(color: p.textPrimary, height: 1.2))),
            if (checks) ...[const SizedBox(width: AtlasSpacing.sm), Icon(Icons.check, size: 20, color: p.success)],
          ]),
        ),
      ],
    ]);
  }
}
