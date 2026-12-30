// CREAZIONE — "Crea personaggio" (mockup approvato "crea-metodo", 29/12/2026): Lucien e i
// quattro modi, tutti con la stessa bozza (30/12/2026). Se una bozza è iniziata, "Ti guido io" la
// riprende e sotto c'è "Butta la bozza e ricomincia" (si chiede conferma).
// Componenti comuni: AtlasFixedHeaderPage, AtlasPageList, AtlasSettingsCard, Lucien.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_routes.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../core/widgets/layout/atlas_page_list.dart';
import '../../../core/widgets/mascot/atlas_mascot.dart';
import '../../../core/widgets/mascot/atlas_speech_bubble.dart';
import '../../../core/widgets/mascot/lucien_mood.dart';
import '../../../core/widgets/settings/atlas_settings_card.dart';
import '../../mascot/presentation/guide/guide_steps.dart';
import '../../mascot/presentation/guide/guide_target.dart';
import '../../mascot/presentation/guide/page_guide_gate.dart';
import '../data/creation_draft_provider.dart';
import '../domain/creation_draft.dart';
import 'creation_replace.dart';

/// Altezza di Lucien accanto al fumetto (come nell'elenco dei personaggi).
const double _lucienSize = 96;

class CreationMethodPage extends ConsumerWidget {
  const CreationMethodPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final started = !ref.watch(creationDraftProvider).isEmpty;
    return PageGuideGate(
      page: PageGuides.creation,
      child: AtlasFixedHeaderPage(
      title: l10n.creationTitle,
      trailing: (context, width) => const PageGuideButton(page: PageGuides.creation),
      onBack: () => context.pop(),
      body: AtlasPageList(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          const AtlasMascot(mood: LucienMood.saluta, size: _lucienSize),
          Expanded(child: AtlasSpeechBubble(speaker: l10n.mascotName, text: l10n.creationMethodLucien)),
        ]),
        GuideTarget(
          id: GuideTargets.creationGuided,
          child: AtlasSettingsCard(
            key: const Key('creation-method-guided'),
            icon: Icons.auto_stories_outlined,
            title: l10n.creationMethodGuided,
            subtitle: started ? l10n.creationMethodResume : l10n.creationMethodGuidedHint,
            onTap: () => context.push(AppRoutes.creationGuided),
          ),
        ),
        GuideTarget(
          id: GuideTargets.creationOthers,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: AtlasSpacing.sm, children: [
            AtlasSettingsCard(
              key: const Key('creation-method-quick'),
              icon: Icons.edit_outlined,
              title: l10n.creationMethodQuick,
              subtitle: l10n.creationMethodQuickHint,
              onTap: () => context.push(AppRoutes.creationQuick),
            ),
            AtlasSettingsCard(
              key: const Key('creation-method-random'),
              icon: Icons.casino_outlined,
              title: l10n.creationMethodRandom,
              subtitle: l10n.creationMethodRandomHint,
              onTap: () => context.push(AppRoutes.creationRandom),
            ),
            AtlasSettingsCard(
              key: const Key('creation-method-ready'),
              icon: Icons.person_outline,
              title: l10n.creationMethodReady,
              subtitle: l10n.creationMethodReadyHint,
              onTap: () => context.push(AppRoutes.creationReady),
            ),
          ]),
        ),
        if (started)
          TextButton(
            key: const Key('creation-restart'),
            onPressed: () => replaceDraft(context, ref, const CreationDraft()),
            child: Text(l10n.creationRestart, textAlign: TextAlign.center),
          ),
      ]),
      ),
    );
  }
}
