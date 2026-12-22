// Sottopagina Impostazioni > Informazioni (come AmaterasuTrip), 03/12/2026:
// logo e motto; Versione con data (tocco → Novità); Domande frequenti (faq_page.dart);
// Crediti (SRD 5.2, dadi, caratteri, "non affiliato con Wizards of the Coast");
// Licenze (pagina di Flutter + dadi e caratteri); Contatti; Segnala un problema,
// Suggerisci un'idea, Segnala un problema di sicurezza (modulo comune
// support_form.dart che prepara l'email). 7 tocchi sul logo
// = modalità sviluppatore (decide il server); la sua voce compare qui.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/app_routes.dart';
import '../../../../core/changelog/changelog.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/utils/app_info.dart';
import '../../../../core/widgets/brand/atlas_brand.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../../mascot/provider/mascot_provider.dart';
import '../../../support/support_email.dart';
import '../../provider/dev_mode_provider.dart';
import '../../provider/regional_provider.dart';
import '../widgets/information/support_form.dart';
import '../widgets/information/dev_mode_tap.dart';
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final info = ref.watch(packageInfoProvider).value;
    final version = info?.version ?? '…';
    final build = info?.buildNumber ?? '…';
    // Data della versione installata, dalle Novità (changelog.json).
    final entry = (ref.watch(changelogProvider).value ?? const [])
        .where((e) => e.version == version)
        .firstOrNull;
    final date = DateTime.tryParse(entry?.date ?? '');
    final versionText = date == null
        ? l10n.infoVersionValue(version, build)
        : l10n.infoVersionDated(version, build, ref.watch(atlasFormatsProvider).date(date));
    void form(SupportKind kind) =>
        showSupportForm(context, kind, version: version, build: build);
    return SettingsSubpage(
      title: l10n.settingsInformation,
      subtitle: l10n.settingsInformationSubtitle,
      children: [
        // Logo e motto (decisione del 03/12/2026).
        // 7 tocchi sul logo = richiesta della modalità sviluppatore (dev_mode_tap.dart).
        const DevModeTap(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: AtlasSpacing.md),
            child: AtlasBrand(emblemSize: 96, nameSize: 28, showMotto: true),
          ),
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setNews,
          title: l10n.infoVersion,
          subtitle: versionText,
          onTap: () => context.push(AppRoutes.newsSettings),
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setFaq,
          title: l10n.infoFaq,
          subtitle: l10n.infoFaqSubtitle,
          onTap: () => context.push(AppRoutes.faq),
        ),
        // Q11-2: rivedere la guida di Lucien (si apre sopra la Home).
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setGuide,
          title: l10n.infoLucienGuide,
          subtitle: l10n.infoLucienGuideSubtitle,
          onTap: () {
            ref.read(guideRequestProvider.notifier).open();
            context.go(AppRoutes.home);
          },
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setCredits,
          title: l10n.infoCredits,
          subtitle: l10n.infoCreditsSubtitle,
          expanded: _creditsOpen,
          onTap: () => setState(() => _creditsOpen = !_creditsOpen),
          children: [
            SelectableText(
              l10n.infoCreditsBody,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: context.atlas.textMuted),
            ),
          ],
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setLicenses,
          title: l10n.infoLicenses,
          subtitle: l10n.infoLicensesSubtitle,
          onTap: () => showLicensePage(
            context: context,
            applicationName: 'AtlasLantern',
            applicationVersion: '$version ($build)',
          ),
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setEmail,
          title: l10n.infoContact,
          subtitle: supportEmailAddress,
          onTap: () => openSupportEmail(Uri(scheme: 'mailto', path: supportEmailAddress)),
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setReport,
          title: l10n.supportBug,
          subtitle: l10n.supportBugSubtitle,
          onTap: () => form(SupportKind.bug),
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setIdea,
          title: l10n.supportIdea,
          subtitle: l10n.supportIdeaSubtitle,
          onTap: () => form(SupportKind.idea),
        ),
        if (ref.watch(devModeProvider).enabled)
          AtlasSettingsCard(
            iconAsset: AtlasIcons.setDeveloper,
            title: l10n.devMode,
            subtitle: l10n.devModeSubtitle,
            onTap: () => context.push(AppRoutes.developer),
          ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setSecurity,
          title: l10n.supportSecurity,
          subtitle: l10n.supportSecuritySubtitle,
          onTap: () => form(SupportKind.security),
        ),
      ],
    );
  }
}
