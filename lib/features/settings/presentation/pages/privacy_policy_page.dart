// Impostazioni > Dati e privacy > Informativa privacy: testo fisso dentro l'app
// (si legge anche offline), come AmaterasuTrip. Testo nei file di traduzione
// (privacyPolicyBody). Visibile solo quando FeatureFlags.privacyPolicyApproved è true.
// Bozza da approvare: docs/decisioni/INFORMATIVA-PRIVACY-BOZZA.md.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../widgets/settings_subpage.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsSubpage(
      title: l10n.dataPrivacyPolicy,
      subtitle: l10n.dataPrivacyPolicySubtitle,
      children: [
        SelectableText(
          l10n.privacyPolicyBody,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: context.atlas.textPrimary),
        ),
      ],
    );
  }
}
