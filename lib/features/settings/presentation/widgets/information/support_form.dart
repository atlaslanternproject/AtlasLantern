// Modulo UNICO per "Segnala un problema", "Suggerisci un'idea" e "Segnala un
// problema di sicurezza" (Informazioni, 03/12/2026): un pop-up con un campo di
// testo; "Prepara l'email" apre l'app di posta con oggetto, testo scritto, traccia
// e righe tecniche (support_email.dart). Niente viene inviato o salvato dall'app:
// l'email la manda l'utente. Per la sicurezza c'è l'avviso di non scrivere password.
import 'package:flutter/material.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../support/support_email.dart';

Future<void> showSupportForm(
  BuildContext context,
  SupportKind kind, {
  required String version,
  required String build,
}) async {
  final l10n = context.l10n;
  final (title, subject, template) = switch (kind) {
    SupportKind.bug => (l10n.supportBug, l10n.supportBugSubject, l10n.supportBugBody),
    SupportKind.idea => (l10n.supportIdea, l10n.supportIdeaSubject, l10n.supportIdeaBody),
    SupportKind.security =>
      (l10n.supportSecurity, l10n.supportSecuritySubject, l10n.supportSecurityBody),
  };
  final controller = TextEditingController();
  final text = await showAtlasPopup<String>(
    context,
    (popupContext) => AtlasPopup(
      title: title,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (kind == SupportKind.security) ...[
            Row(children: [
              Icon(Icons.warning_amber_rounded, color: popupContext.atlas.warning),
              const SizedBox(width: AtlasSpacing.sm),
              Expanded(child: Text(l10n.supportSecurityWarning)),
            ]),
            const SizedBox(height: AtlasSpacing.sm),
          ],
          TextField(
            controller: controller,
            minLines: 4,
            maxLines: 8,
            maxLength: 2000,
            style: TextStyle(color: popupContext.atlas.textPrimary),
            decoration: InputDecoration(hintText: template),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(popupContext),
          child: Text(l10n.commonCancel),
        ),
        AtlasPopupButton(
          text: l10n.supportPrepareEmail,
          onPressed: () => Navigator.pop(popupContext, controller.text),
        ),
      ],
    ),
  );
  if (text == null || !context.mounted) return;
  final info = supportTechnicalInfo(
    version: version,
    build: build,
    languageCode: Localizations.localeOf(context).languageCode,
  );
  final body = text.trim().isEmpty ? template : text.trim();
  final opened = await openSupportEmail(
    supportEmailUri(subject: subject, body: '$body\n\n—\n$info'),
  );
  if (!opened && context.mounted) {
    // Nessuna app di posta: si mostra l'indirizzo da copiare.
    await showAtlasMessage(context, l10n.supportNoMailApp(supportEmailAddress));
  }
}
