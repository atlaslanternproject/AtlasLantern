// Sottopagina Impostazioni > Informazioni (come AmaterasuTrip):
// Versione (tocco → elenco delle Novità), Crediti (si apre sul posto),
// Licenze (pagina di Flutter + dadi e Lexend), Segnala un problema,
// Suggerisci un'idea (email già compilata, support_email.dart).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/app_routes.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/utils/app_info.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/brand/atlas_brand.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../../support/support_email.dart';
import '../widgets/settings_subpage.dart';

class InformationSettingsPage extends ConsumerStatefulWidget {
  const InformationSettingsPage({super.key});

  @override
  ConsumerState<InformationSettingsPage> createState() =>
      _InformationSettingsPageState();
}

class _InformationSettingsPageState
    extends ConsumerState<InformationSettingsPage> {
  bool _creditsOpen = false;

  Future<void> _email(SupportKind kind, String version, String build) async {
    final l10n = context.l10n;
    final info = supportTechnicalInfo(
      version: version,
      build: build,
      languageCode: Localizations.localeOf(context).languageCode,
    );
    final uri = supportEmailUri(
      subject: kind == SupportKind.bug
          ? l10n.supportBugSubject
          : l10n.supportIdeaSubject,
      body: '${kind == SupportKind.bug ? l10n.supportBugBody : l10n.supportIdeaBody}'
          '\n\n—\n$info',
    );
    final opened = await openSupportEmail(uri);
    if (!opened && mounted) {
      // Nessuna app di posta: si mostra l'indirizzo da copiare.
      await showAtlasMessage(context, l10n.supportNoMailApp(supportEmailAddress));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final info = ref.watch(packageInfoProvider).value;
    final version = info?.version ?? '…';
    final build = info?.buildNumber ?? '…';
    return SettingsSubpage(
      title: l10n.settingsInformation,
      subtitle: l10n.settingsInformationSubtitle,
      children: [
        // Logo e motto (decisione del 03/12/2026).
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AtlasSpacing.md),
          child: AtlasBrand(emblemSize: 96, nameSize: 28, showMotto: true),
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setNews,
          title: l10n.infoVersion,
          subtitle: l10n.infoVersionValue(version, build),
          onTap: () => context.push(AppRoutes.newsSettings),
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setCredits,
          title: l10n.infoCredits,
          subtitle: l10n.infoCreditsSubtitle,
          expanded: _creditsOpen,
          onTap: () => setState(() => _creditsOpen = !_creditsOpen),
          children: [
            Text(
              l10n.infoCreditsBody,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: context.atlas.textMuted),
            ),
          ],
        ),
        AtlasSettingsCard(
          icon: Icons.description_outlined,
          title: l10n.infoLicenses,
          subtitle: l10n.infoLicensesSubtitle,
          onTap: () => showLicensePage(
            context: context,
            applicationName: 'AtlasLantern',
            applicationVersion: '$version ($build)',
          ),
        ),
        AtlasSettingsCard(
          icon: Icons.bug_report_outlined,
          title: l10n.supportBug,
          subtitle: l10n.supportBugSubtitle,
          onTap: () => _email(SupportKind.bug, version, build),
        ),
        AtlasSettingsCard(
          icon: Icons.lightbulb_outline,
          title: l10n.supportIdea,
          subtitle: l10n.supportIdeaSubtitle,
          onTap: () => _email(SupportKind.idea, version, build),
        ),
      ],
    );
  }
}
