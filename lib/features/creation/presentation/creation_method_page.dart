// CREAZIONE — "Crea personaggio" (mockup approvato "crea-metodo", 29/12/2026): Lucien e i
// quattro modi, tutti con la stessa bozza (30/12/2026). Se una bozza è iniziata, "Ti guido io" la
// riprende e sotto c'è "Butta la bozza e ricomincia" (si chiede conferma).
// Sul computer le strade stanno due per due, larghe come i passi. Componenti comuni:
// AtlasFixedHeaderPage, AtlasPageList, CreationMethodCard, Lucien.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_routes.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/widgets/icons/atlas_icon.dart';
import '../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../core/widgets/layout/atlas_page_list.dart';
import '../../../core/widgets/mascot/atlas_mascot.dart';
import '../../../core/widgets/mascot/atlas_speech_bubble.dart';
import '../../../core/widgets/mascot/lucien_mood.dart';
import '../../mascot/presentation/guide/guide_steps.dart';
import '../../mascot/presentation/guide/guide_target.dart';
import '../../mascot/presentation/guide/page_guide_gate.dart';
import '../data/creation_draft_provider.dart';
import '../domain/creation_draft.dart';
import 'creation_method_card.dart';
import 'creation_replace.dart';

/// Altezza di Lucien accanto al fumetto (come nell'elenco dei personaggi).
const double _lucienSize = 96;

class CreationMethodPage extends ConsumerWidget {
  const CreationMethodPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final started = !ref.watch(creationDraftProvider).isEmpty;
    final width = MediaQuery.sizeOf(context).width;
    final wide = AtlasLayout.formFactor(width) == AtlasFormFactor.computer;
    Widget way(String id, String icon, String title, String subtitle, String route) => CreationMethodCard(
          key: Key('creation-method-$id'),
          icon: icon,
          title: title,
          subtitle: subtitle,
          onTap: () => context.push(route),
        );
    final guided = GuideTarget(
      id: GuideTargets.creationGuided,
      child: way('guided', AtlasIcons.setBeginner, l10n.creationMethodGuided, started ? l10n.creationMethodResume : l10n.creationMethodGuidedHint, AppRoutes.creationGuided),
    );
    final quick = way('quick', AtlasIcons.setEdit, l10n.creationMethodQuick, l10n.creationMethodQuickHint, AppRoutes.creationQuick);
    final random = way('random', AtlasIcons.setDice, l10n.creationMethodRandom, l10n.creationMethodRandomHint, AppRoutes.creationRandom);
    final ready = way('ready', AtlasIcons.setMainCharacter, l10n.creationMethodReady, l10n.creationMethodReadyHint, AppRoutes.creationReady);
    Widget pair(Widget a, Widget b) => IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: AtlasSpacing.sm2, children: [Expanded(child: a), Expanded(child: b)]),
        );
    return PageGuideGate(
      page: PageGuides.creation,
      child: AtlasFixedHeaderPage(
      title: l10n.creationTitle,
      trailing: (context, width) => const PageGuideButton(page: PageGuides.creation),
      onBack: () => context.pop(),
      contentWidth: wide ? (available) => AtlasLayout.creationContentWidth(available, screenWidth: width) : null,
      body: AtlasPageList(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          const AtlasMascot(mood: LucienMood.saluta, size: _lucienSize),
          Expanded(child: AtlasSpeechBubble(speaker: l10n.mascotName, text: l10n.creationMethodLucien)),
        ]),
        if (wide)
          GuideTarget(
            id: GuideTargets.creationOthers,
            child: Column(spacing: AtlasSpacing.sm2, children: [pair(guided, quick), pair(random, ready)]),
          )
        else ...[
          guided,
          GuideTarget(
            id: GuideTargets.creationOthers,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: AtlasSpacing.sm, children: [quick, random, ready]),
          ),
        ],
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
