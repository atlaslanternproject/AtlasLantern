// Due card sempre in vista sopra la mappa (Q11-4, 09/12/2026, mockup Main):
// "Prossima sessione" (in arrivo finché non ci sono le campagne) e "Continua"
// (l'ultima pagina aperta: last_page_provider.dart). Card piene (testo AAA, Q11-1).
// Con il testo grande vanno una sotto l'altra (sotto _stackBelow px di larghezza a card).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/feedback/coming_soon.dart';
import '../provider/last_page_provider.dart';
import 'continue_target.dart';
import '../../mascot/presentation/guide/guide_steps.dart';
import '../../mascot/presentation/guide/guide_target.dart';
import '../../../core/widgets/common/atlas_hover.dart';

const double _stackBelow = 150;

class HomeQuickCards extends ConsumerWidget {
  const HomeQuickCards({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final last = ref.watch(lastPageProvider);
    final (title, section) = last == null ? (l10n.homeContinueNone, '') : continueLabel(l10n, last);
    final cards = [
      _QuickCard(
        key: const Key('home-next-session'),
        kicker: l10n.homeNextSession,
        title: l10n.homeComingSoon,
        detail: l10n.homeNextSessionSoon,
        onTap: () => showComingSoon(context, message: l10n.homeNextSessionSoon),
      ),
      // Illuminata dalla guida di Lucien (passo 3: "Continua").
      GuideTarget(
        id: GuideTargets.homeContinue,
        child: _QuickCard(
          key: const Key('home-continue'),
          kicker: l10n.homeContinue,
          title: title,
          detail: section,
          onTap: last == null ? null : () => openContinue(context, ref, last),
        ),
      ),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final side = box.maxWidth / 2 / scale >= _stackBelow;
        return side
            ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: cards[0]),
                    const SizedBox(width: AtlasSpacing.sm),
                    Expanded(child: cards[1]),
                  ],
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  cards[0],
                  const SizedBox(height: AtlasSpacing.sm),
                  cards[1],
                ],
              );
      },
    );
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({super.key, required this.kicker, required this.title, required this.detail, this.onTap});
  final String kicker;
  final String title;
  final String detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    return Semantics(
      button: onTap != null,
      label: '$kicker: $title. $detail',
      excludeSemantics: true,
      child: AtlasHover(
        radius: AtlasRadius.md,
        scale: 1.02,
        child: Material(
          color: p.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AtlasRadius.md),
            side: BorderSide(color: p.border),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AtlasRadius.md),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.sm2, vertical: AtlasSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kicker.toUpperCase(),
                      style: AtlasText.subtitle.copyWith(
                        color: p.primary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      title,
                      style: AtlasText.lead.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold),
                    ),
                    if (detail.isNotEmpty) Text(detail, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
