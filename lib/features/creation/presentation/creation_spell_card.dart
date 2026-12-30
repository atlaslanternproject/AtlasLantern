// CREAZIONE — scheda breve di un incantesimo toccato (mockup "crea-incantesimi"): livello, scuola,
// tempo di lancio, gittata, durata e l'inizio del testo SRD, più "Scopri di più" (la carta della
// Biblioteca). I dati sono quelli delle carte (entry_facts.dart): nessun testo scritto qui.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../compendium/domain/compendium_entry.dart';
import '../../../compendium/presentation/browse/entry_labels.dart';
import '../../../compendium/presentation/entry_facts.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../settings/provider/regional_provider.dart';
import 'creation_detail_card.dart';
import 'creation_panorama.dart';

class CreationSpellCard extends ConsumerWidget {
  const CreationSpellCard({super.key, required this.entry});

  final CompendiumEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final labels = EntryLabels.of(context, entry);
    final wanted = {l10n.compCastingTime, l10n.compRange, l10n.compDuration};
    final text = entry.textIn(Localizations.localeOf(context).languageCode)?.split('\n\n').first.replaceAll('**', '');
    return CreationDetailCard(
      entry: entry,
      scene: CreationScene.castle,
      facts: [
        labels.subtitle,
        for (final (label, value) in entryFacts(l10n, entry, ref.watch(atlasFormatsProvider)))
          if (wanted.contains(label)) '$label: $value',
      ],
      children: [
        if (text != null)
          Padding(
            padding: const EdgeInsets.only(top: AtlasSpacing.sm),
            child: Text(text, maxLines: 4, overflow: TextOverflow.ellipsis, style: AtlasText.body.copyWith(color: context.atlas.textPrimary)),
          ),
      ],
    );
  }
}
