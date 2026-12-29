// COMPENDIO — riquadro dei DATI di una voce ("Etichetta: valore", entry_facts.dart) con la riga
// "Cambiato rispetto al 2014" se la voce la ha. Estratto da entry_view.dart il 28/12/2026 senza
// cambiarlo, per usarlo anche nella linguetta "Tabella" della scheda della classe (class_view.dart).
// [facts] (29/12/2026): righe già pronte (dati della classe nella riga chiusa); [card] false =
// senza riquadro, dentro un altro contenitore. Colori, spazi e caratteri dai token del tema.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/l10n_extension.dart';
import '../../core/theme/atlas_palette.dart';
import '../../core/theme/atlas_spacing.dart';
import '../../core/theme/atlas_typography.dart';
import '../../core/widgets/cards/atlas_card.dart';
import '../../features/settings/provider/regional_provider.dart';
import '../domain/compendium_entry.dart';
import 'entry_facts.dart';

class EntryFactsCard extends ConsumerWidget {
  const EntryFactsCard({super.key, required this.entry, this.nameOf, this.facts, this.card = true});

  final CompendiumEntry entry;
  final EntryName? nameOf;
  final List<(String, String)>? facts;
  final bool card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final body = AtlasText.body.copyWith(color: context.atlas.textPrimary);
    final bold = body.copyWith(fontWeight: FontWeight.bold);
    final changed = switch (entry.data['changed2014']) {
      final Map m => (m[lang] ?? m['en'])?.toString(),
      final String t => t,
      _ => null,
    };
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (label, value) in facts ?? entryFacts(l10n, entry, ref.watch(atlasFormatsProvider), nameOf: nameOf))
          Padding(
            padding: const EdgeInsets.only(bottom: AtlasSpacing.xs),
            child: Text.rich(
              TextSpan(
                style: body,
                children: [
                  TextSpan(text: l10n.compFactLabel(label), style: bold),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        if (changed != null && changed.isNotEmpty)
          Text.rich(
            TextSpan(
              style: body,
              children: [
                TextSpan(
                  text: l10n.compFactLabel(l10n.compChanged2014),
                  style: bold.copyWith(color: context.atlas.primary),
                ),
                TextSpan(text: changed),
              ],
            ),
          ),
      ],
    );
    return card ? AtlasCard(child: column) : column;
  }
}
