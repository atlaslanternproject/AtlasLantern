// Pagina UNICA per i testi legali fissi dentro l'app (si leggono anche offline):
// Informativa privacy e Termini d'uso (03/12/2026). Testi nei file di traduzione.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../widgets/settings_subpage.dart';

class LegalTextPage extends StatelessWidget {
  const LegalTextPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.body,
  });

  final String title;
  final String subtitle;
  final String body;

  @override
  Widget build(BuildContext context) {
    return SettingsSubpage(
      title: title,
      subtitle: subtitle,
      children: [
        SelectableText(
          body,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: context.atlas.textPrimary),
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
