// Pagina della modalità sviluppatore (03/12/2026), solo dopo il controllo del
// server (team_tap_target.dart). Contiene:
// - informazioni tecniche (versione, piattaforma, schermo, lingua, interruttori);
// - pulsanti di prova (Novità, risultato critico/fallimento, messaggio);
// - griglia di controllo sopra l'app (dev_grid_overlay.dart);
// - "Prova icone e contrasti" (dev_contrast_page.dart);
// - "Prova Lucien" (dev_mascot_page.dart);
// - "Spegni modalità sviluppatore".
// Se si apre senza modalità attiva mostra solo un messaggio (nessun dato).
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/changelog/changelog.dart';
import '../../../../core/changelog/whats_new.dart';
import '../../../../core/config/feature_flags.dart';
import '../../../../core/dice/dice_roll_result.dart';
import '../../../../core/dice/dice_type.dart';
import '../../../../core/dice/widgets/dice_roll_result_view.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/utils/app_info.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../core/dice/prototype/dice_roll_overlay.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../provider/dev_mode_provider.dart';
import '../widgets/gameplay/dice_roll_action.dart';
import '../widgets/settings_subpage.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/app_routes.dart';

class DeveloperPage extends ConsumerWidget {
  const DeveloperPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dev = ref.watch(devModeProvider);
    if (!dev.enabled) {
      return SettingsSubpage(title: l10n.devMode, subtitle: l10n.devModeOff, children: const []);
    }
    final info = ref.watch(packageInfoProvider).value;
    final media = MediaQuery.of(context);
    final tech = [
      'AtlasLantern ${info?.version} (${info?.buildNumber})',
      '${kIsWeb ? 'web' : defaultTargetPlatform.name} · ${Localizations.localeOf(context)}',
      '${media.size.width.round()}×${media.size.height.round()} · dpr ${media.devicePixelRatio}',
      'serverFunctions ${FeatureFlags.serverFunctionsPublished} · rulesV2 ${FeatureFlags.accountRulesV2Published} · terms ${FeatureFlags.termsApproved}',
    ].join('\n');
    Future<void> showRoll(int natural) => showAtlasPopup<void>(
          context,
          (c) => AtlasPopup(
            content: DiceRollResultView(
              result: DiceRollResult(
                  diceType: DiceType.d20, naturalRoll: natural, modifier: 3, total: natural + 3),
            ),
            actions: [AtlasPopupButton(text: c.l10n.commonUnderstood, onPressed: () => Navigator.pop(c))],
          ),
        );
    return SettingsSubpage(
      title: l10n.devMode,
      subtitle: l10n.devModeSubtitle,
      children: [
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setDeveloper,
          title: l10n.devTechInfo,
          subtitle: l10n.devTechInfoSubtitle,
          expanded: true,
          children: [SelectableText(tech, style: TextStyle(color: context.atlas.textSecondary))],
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setNavigation, // icona del layout (08/12: prima non si vedeva)
          title: l10n.devGrid,
          subtitle: l10n.devGridSubtitle,
          onTap: () => ref.read(devModeProvider.notifier).setGrid(!dev.grid),
          trailing: Switch(
            value: dev.grid,
            activeThumbColor: context.atlas.primary,
            onChanged: ref.read(devModeProvider.notifier).setGrid,
          ),
        ),
        // Prova icone e contrasti (08/12/2026 sera): controllo a occhio degli stili.
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setAppearance,
          title: l10n.devContrast,
          subtitle: l10n.devContrastSubtitle,
          onTap: () => context.push(AppRoutes.devContrast),
        ),
        // Prova Lucien (Q11-2): espressioni, fumetto, palpebre e bocca sperimentali.
        AtlasSettingsCard(
          iconAsset: AtlasIcons.devLucien,
          title: l10n.devMascot,
          subtitle: l10n.devMascotSubtitle,
          onTap: () => context.push(AppRoutes.devMascot),
        ),
        // Revisione del compendio (08/12/2026): bozze una alla volta.
        AtlasSettingsCard(
          iconAsset: AtlasIcons.devReview,
          title: l10n.devCompendiumReview,
          subtitle: l10n.devCompendiumReviewSubtitle,
          onTap: () => context.push(AppRoutes.compendiumReview),
        ),
        // Cosa manca (29/12/2026, Parte 9): le sei condizioni del 100% per capitolo.
        AtlasSettingsCard(
          iconAsset: AtlasIcons.devMissing,
          title: l10n.devMissing,
          subtitle: l10n.devMissingSubtitle,
          onTap: () => context.push(AppRoutes.devMissing),
        ),
        // Lista del gruppo (08/12/2026): spenta finché regole e funzione non sono pubblicate.
        AtlasSettingsCard(
          iconAsset: AtlasIcons.devGroup,
          title: l10n.devGroupList,
          subtitle: l10n.devGroupListSubtitle,
          comingSoon: !FeatureFlags.groupListPublished,
          comingSoonMessage: l10n.devGroupListComingSoon,
          onTap: () => context.push(AppRoutes.groupList),
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setNewVersion,
          title: l10n.devTestWhatsNew,
          subtitle: l10n.devTestSubtitle,
          onTap: () async {
            final entries = await ref.read(changelogProvider.future);
            // Rivede il fumetto delle Novità di Lucien sulla Mappa (non segna niente).
            if (entries.isEmpty || !context.mounted) return;
            ref.read(whatsNewProvider.notifier).preview(entries.first);
            context.go(AppRoutes.home);
          },
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.devCritical,
          title: l10n.devTestCritical,
          subtitle: l10n.devTestSubtitle,
          onTap: () => showRoll(20),
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.devFumble,
          title: l10n.devTestFumble,
          subtitle: l10n.devTestSubtitle,
          onTap: () => showRoll(1),
        ),
        // Prototipo dadi 3D disegnati nel codice (07/12/2026): il tiro vero lo fa
        // DiceService, il prototipo mostra solo l'animazione. 28/12/2026: anche qui il tiro passa da
        // rollDice e segue Torre > Gameplay (Manuale = si scrive il dado vero, poi l'animazione).
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setDice,
          title: l10n.devDice3d,
          subtitle: l10n.devDice3dSubtitle,
          expanded: true,
          children: [
            Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.sm, children: [
              for (final type in [DiceType.d6, DiceType.d20])
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                  icon: AtlasIcon(AtlasIcons.setDice, color: context.atlas.primary, size: 20),
                  label: Text(l10n.diceTestRoll(type.name)),
                  onPressed: () async {
                    final entry = await rollDice(context, ref, type);
                    if (entry != null && context.mounted) await showDicePrototypeRoll(context, entry.result);
                  },
                ),
            ]),
          ],
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.devTurnOff,
          title: l10n.devModeTurnOff,
          subtitle: l10n.devModeTurnOffSubtitle,
          onTap: () {
            ref.read(devModeProvider.notifier).disable();
            Navigator.of(context).maybePop();
          },
        ),
      ],
    );
  }
}
