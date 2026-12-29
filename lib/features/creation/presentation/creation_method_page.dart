// CREAZIONE — "Crea personaggio" (mockup approvato "crea-metodo", 29/12/2026): Lucien e i
// quattro modi. "Ti guido io" apre i dieci passi (creation_page.dart); Scheda veloce,
// Personaggio casuale e Personaggi pronti sono "in arrivo" (vengono dopo la guidata).
// Componenti comuni: AtlasFixedHeaderPage, AtlasPageList, AtlasSettingsCard, Lucien.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_routes.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../core/widgets/layout/atlas_page_list.dart';
import '../../../core/widgets/mascot/atlas_mascot.dart';
import '../../../core/widgets/mascot/atlas_speech_bubble.dart';
import '../../../core/widgets/mascot/lucien_mood.dart';
import '../../../core/widgets/settings/atlas_settings_card.dart';

/// Altezza di Lucien accanto al fumetto (come nell'elenco dei personaggi).
const double _lucienSize = 96;

class CreationMethodPage extends StatelessWidget {
  const CreationMethodPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AtlasFixedHeaderPage(
      title: l10n.creationTitle,
      onBack: () => context.pop(),
      body: AtlasPageList(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          const AtlasMascot(mood: LucienMood.saluta, size: _lucienSize),
          Expanded(child: AtlasSpeechBubble(speaker: l10n.mascotName, text: l10n.creationMethodLucien)),
        ]),
        AtlasSettingsCard(
          key: const Key('creation-method-guided'),
          icon: Icons.auto_stories_outlined,
          title: l10n.creationMethodGuided,
          subtitle: l10n.creationMethodGuidedHint,
          onTap: () => context.push(AppRoutes.creationGuided),
        ),
        AtlasSettingsCard(
          key: const Key('creation-method-quick'),
          icon: Icons.edit_outlined,
          title: l10n.creationMethodQuick,
          subtitle: l10n.creationMethodQuickHint,
          comingSoon: true,
        ),
        AtlasSettingsCard(
          key: const Key('creation-method-random'),
          icon: Icons.casino_outlined,
          title: l10n.creationMethodRandom,
          subtitle: l10n.creationMethodRandomHint,
          comingSoon: true,
        ),
        AtlasSettingsCard(
          key: const Key('creation-method-ready'),
          icon: Icons.person_outline,
          title: l10n.creationMethodReady,
          subtitle: l10n.creationMethodReadyHint,
          comingSoon: true,
        ),
      ]),
    );
  }
}
