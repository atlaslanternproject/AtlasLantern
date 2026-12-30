// CREAZIONE — il personaggio in un riquadro (disegni "crea-riepilogo", "casuale", "pronto"): icona
// della classe, nome, specie, classe e background, e i quattro numeri. UNICO per il Riepilogo, la
// Scheda veloce, il Casuale e i Pronti (30/12/2026).
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/cards/atlas_card.dart';
import '../domain/creation_view.dart';
import 'creation_detail_card.dart';
import 'creation_names.dart';
import 'creation_portrait.dart';
import 'creation_why.dart';

class CreationHeroCard extends StatelessWidget {
  const CreationHeroCard({super.key, required this.view, this.title, this.children = const []});

  final CreationView view;

  /// Al posto del nome (Casuale e Pronti non hanno un nome).
  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final name = view.draft.name.trim();
    final who = CreationNames.of(context, view.catalog).who(view);
    return AtlasCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          if (view.cls != null) ...[
            // Con un titolo è una proposta (Casuale): il ritratto è solo della bozza.
            title == null ? CreationHeroIcon(cls: view.cls!, size: 72) : CreationRoundIcon(entry: view.cls!, size: 72),
            const SizedBox(width: AtlasSpacing.md)],
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title ?? (name.isEmpty ? context.l10n.creationNoName : name),
                  key: const Key('creation-hero-name'), style: AtlasText.sectionTitle.copyWith(color: p.gold).withTitleFont(context)),
              if (who.isNotEmpty) Text(who, key: const Key('creation-hero-who'), style: AtlasText.body.copyWith(color: p.textSecondary, height: 1.2)),
            ]),
          ),
        ]),
        const SizedBox(height: AtlasSpacing.md),
        CreationNumbersRow(view: view),
        ...children,
      ]),
    );
  }
}
