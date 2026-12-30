// CREAZIONE — riga larga con icona, nome e dati sotto (mockup "crea-background"); la scelta fatta
// è in oro (creation_gold.dart). Una voce senza i dati per i calcoli si vede ma non si sceglie.
import 'package:flutter/material.dart';
import '../../../compendium/domain/compendium_entry.dart';
import '../../../compendium/presentation/entry_icon.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../domain/creation_options.dart';
import 'creation_gold.dart';

class CreationRowCard extends StatelessWidget {
  const CreationRowCard({super.key, required this.entry, required this.lines, required this.selected, required this.onTap});

  final CompendiumEntry entry;
  final List<String> lines;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final usable = creationUnusable(entry).isEmpty;
    final name = entry.displayName(Localizations.localeOf(context).languageCode);
    final all = [...lines, if (!usable) context.l10n.creationMissingData];
    return Semantics(
      button: true,
      selected: selected,
      enabled: usable,
      label: [name, ...all].join('. '),
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: usable ? onTap : null,
          borderRadius: BorderRadius.circular(AtlasRadius.md),
          child: Ink(
            padding: EdgeInsets.symmetric(horizontal: AtlasSpacing.sm2, vertical: AtlasLayout.isPhone(context) ? AtlasSpacing.sm : AtlasSpacing.sm2),
            decoration: creationBox(p, selected: selected),
            child: Row(children: [
              Opacity(opacity: usable ? 1 : .5, child: EntryIcon(entry: entry, size: 44)),
              const SizedBox(width: AtlasSpacing.sm2),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(name, style: AtlasText.body.copyWith(color: usable ? p.textPrimary : p.textMuted, fontWeight: FontWeight.bold, height: 1.2)),
                  for (final l in all) Text(l, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
