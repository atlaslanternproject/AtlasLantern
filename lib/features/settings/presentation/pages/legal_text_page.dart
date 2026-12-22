// Pagina UNICA per i testi legali fissi dentro l'app (si leggono anche offline):
// Informativa privacy e Termini d'uso (03/12/2026). Testi nei file di traduzione.
// Dal 08/12/2026 stesso aspetto della pagina pubblica /privacy: titolo con la data
// dell'ultimo aggiornamento, una card per sezione con il suo titoletto, elenchi.
// Divisione del testo: core/legal/legal_sections.dart (la stessa della pagina pubblica).
// [publicUrl]: se c'è, pulsante "Apri la versione pubblica" (si apre nel browser).
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/legal/legal_sections.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/cards/atlas_card.dart';
import '../widgets/settings_subpage.dart';

class LegalTextPage extends StatelessWidget {
  const LegalTextPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.body,
    this.publicUrl,
  });

  final String title;
  final String subtitle;
  final String body;
  final String? publicUrl;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final doc = parseLegalText(body);
    final text = Theme.of(context).textTheme.bodyMedium?.copyWith(color: p.textPrimary);
    Widget line(LegalLine l) => Padding(
          padding: const EdgeInsets.only(bottom: AtlasSpacing.xs),
          child: l.bullet
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('•  ', style: text?.copyWith(color: p.primary)),
                  Expanded(child: SelectableText(l.text, style: text)),
                ])
              : SelectableText(l.text, style: text),
        );
    return SettingsSubpage(
      title: title,
      subtitle: subtitle,
      children: [
        Text(doc.title, style: AtlasText.sectionTitle.copyWith(color: p.textPrimary)),
        for (final s in doc.sections)
          if (s.heading != null || s.lines.isNotEmpty)
            AtlasCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (s.heading != null) ...[
                  Text(s.heading!, style: AtlasText.optionTitle.copyWith(color: p.textPrimary)),
                  const SizedBox(height: AtlasSpacing.sm),
                ],
                for (final l in s.lines) line(l),
              ]),
            ),
        if (publicUrl != null)
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
            icon: Icon(Icons.open_in_new, color: p.primary),
            label: Text(context.l10n.legalOpenPublic),
            onPressed: () => launchUrl(Uri.parse(publicUrl!), mode: LaunchMode.externalApplication),
          ),
      ],
    );
  }
}

/// Termini d'uso: visibili quando FeatureFlags.termsApproved è true
/// (bozza da approvare: docs/decisioni/TERMINI-BOZZA.md).
class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LegalTextPage(
      title: l10n.dataTerms,
      subtitle: l10n.dataTermsSubtitle,
      body: l10n.termsBody,
    );
  }
}
