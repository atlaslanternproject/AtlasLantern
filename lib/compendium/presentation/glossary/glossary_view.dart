// COMPENDIO — carta di un termine del GLOSSARIO (29/12/2026): la definizione (glossary.dart) e,
// se il termine richiama una voce, il pulsante per aprirla. Il testo della voce richiamata non
// si copia: si legge da lei. Mai un collegamento verso una voce che chi guarda non vede.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/cards/atlas_card.dart';
import '../../domain/compendium_entry.dart';
import '../../domain/glossary.dart';
import '../../providers/compendium_providers.dart';
import '../browse/entry_viewer.dart';
import '../entry_text.dart';

class GlossaryView extends ConsumerWidget {
  const GlossaryView({super.key, required this.entry});

  final CompendiumEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final visible = ref.watch(visibleCompendiumProvider).value ?? const <CompendiumEntry>[];
    final refId = glossaryRef(entry);
    final target = refId == null ? null : visible.where((e) => e.id == refId).firstOrNull;
    final text = glossaryDefinition(entry, target, lang);
    return AtlasCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (text != null)
          EntryText(text)
        else
          Text(l10n.compTextComing, style: AtlasText.body.copyWith(color: context.atlas.textMuted)),
        if (target != null) ...[
          const SizedBox(height: AtlasSpacing.md),
          Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
              child: OutlinedButton(
                key: const Key('glossary-view-open'),
                onPressed: () => openEntryViewer(context, [target], 0),
                child: Text(l10n.glossaryOpenEntry(target.displayName(lang))),
              ),
            ),
          ),
        ],
      ]),
    );
  }
}
