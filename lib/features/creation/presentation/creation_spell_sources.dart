// CREAZIONE — "Da altre fonti, già pronti" (mockup "crea-incantesimi"): trucchetti e incantesimi
// che arrivano da talenti, specie e privilegi, con la provenienza. Non contano nei numeri della
// classe. Toccandoli si apre la carta della Biblioteca. Letti da CreationView.grants. Sul telefono
// stanno in una riga chiusa.
import 'package:flutter/material.dart';
import '../../../compendium/domain/compendium_entry.dart';
import '../../../compendium/presentation/browse/entry_labels.dart';
import '../../../compendium/presentation/browse/entry_viewer.dart';
import '../../../compendium/presentation/entry_icon.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/cards/atlas_fold_row.dart';
import '../domain/creation_choice.dart';
import '../domain/creation_view.dart';
import 'creation_names.dart';
import 'creation_widgets.dart';

class CreationSpellSources extends StatelessWidget {
  const CreationSpellSources({super.key, required this.view});

  final CreationView view;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final names = CreationNames.of(context, view.catalog);
    final list = <(CompendiumEntry, CreationGrant)>[
      for (final g in view.grants)
        if ((g.kind == GrantKind.cantrip || g.kind == GrantKind.spell) && !const {'cantrips', 'book', 'prepared'}.contains(g.slot))
          if (view.catalog.byId[g.id] case final e?) (e, g),
    ];
    if (list.isEmpty) return const SizedBox.shrink();
    final phone = AtlasLayout.isPhone(context);
    final body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (!phone) CreationSectionTitle(l10n.creationOtherSources),
      Text(l10n.creationOtherSourcesHint, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
      for (final (i, (e, g)) in list.indexed)
        Padding(
          padding: const EdgeInsets.only(top: AtlasSpacing.sm),
          child: Material(
            color: p.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.md), side: BorderSide(color: p.border)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: Key('creation-source-${e.id}'),
              onTap: () => openEntryViewer(context, [for (final x in list) x.$1], i),
              child: Padding(
                padding: const EdgeInsets.all(AtlasSpacing.sm2),
                child: Row(children: [
                  EntryIcon(entry: e, size: 40),
                  const SizedBox(width: AtlasSpacing.sm2),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(e.displayName(names.lang), style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold, height: 1.2)),
                      Text('${EntryLabels.of(context, e).levelShort} · ${names.from(g)}', style: AtlasText.subtitle.copyWith(color: p.success)),
                    ]),
                  ),
                  Icon(Icons.chevron_right, color: p.textMuted),
                ]),
              ),
            ),
          ),
        ),
    ]);
    if (!phone) return KeyedSubtree(key: const Key('creation-spell-sources'), child: body);
    return AtlasFoldRow(
      key: const Key('creation-spell-sources'),
      leading: Icon(Icons.star_outline, color: p.primary),
      title: l10n.creationOtherSources,
      preview: [for (final (e, _) in list) e.displayName(names.lang)].join(', '),
      child: body,
    );
  }
}
