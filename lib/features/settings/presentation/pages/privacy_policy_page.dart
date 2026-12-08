// Impostazioni > Dati e privacy > Informativa privacy: testo fisso dentro l'app
// (si legge anche offline), come AmaterasuTrip. Testo nei file di traduzione
// (privacyPolicyBody). Visibile solo quando FeatureFlags.privacyPolicyApproved è true.
// Bozza approvata: docs/decisioni/INFORMATIVA-PRIVACY-BOZZA.md.
// Dal 03/12/2026 usa la pagina comune dei testi legali (legal_text_page.dart); dal
// 08/12/2026 con lo stesso aspetto della pagina pubblica e il pulsante per aprirla.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/legal/privacy_web_page.dart' show privacyPublicUrl;
import 'legal_text_page.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LegalTextPage(
      title: l10n.dataPrivacyPolicy,
      subtitle: l10n.dataPrivacyPolicySubtitle,
      body: l10n.privacyPolicyBody,
      publicUrl: privacyPublicUrl,
    );
  }
}
