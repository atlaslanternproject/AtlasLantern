// PERSONAGGI — avviso "Modifica non salvata" (F5.2, 22/12/2026, nel pop-up comune).
// Dice quale personaggio, perché (save_issue.dart) e che la modifica è ancora sul
// dispositivo. Scelte: "Riprova" (la rimanda: monete e quantità come differenza, quindi
// non si contano due volte), "Lascia stare" (la toglie dall'elenco), tocco fuori = decide
// dopo (resta nell'elenco e l'uscita continua ad avvisare). Lo mostreranno le pagine dei
// personaggi (F5.3) quando arriva un nuovo elemento in saveIssuesProvider
// (save_issue_watcher.dart).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n_extension.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../l10n/app_localizations.dart';
import '../data/save_issue_store.dart';
import '../domain/save_issue.dart';
import '../providers/character_providers.dart';
import '../../../core/widgets/icons/atlas_icon.dart';

/// Il perché, in parole semplici.
String saveIssueReason(AppLocalizations l10n, String reason) {
  if (reason.startsWith(saveIssueInvalid)) return l10n.characterSaveReasonInvalid;
  if (reason == 'permission-denied') return l10n.characterSaveReasonDenied;
  return l10n.characterSaveReasonOther;
}

String saveIssueMessage(AppLocalizations l10n, SaveIssue issue) =>
    l10n.characterSaveIssueBody(issue.characterName, saveIssueReason(l10n, issue.reason));

enum _Choice { retry, discard }

/// Mostra l'avviso per [issue] e applica la scelta.
Future<void> showSaveIssue(BuildContext context, WidgetRef ref, SaveIssue issue) async {
  final l10n = context.l10n;
  final issues = ref.read(saveIssuesProvider.notifier);
  final saver = ref.read(characterSaverProvider);
  final choice = await showAtlasPopup<_Choice>(
    context,
    (popupContext) => AtlasPopup(
      iconAsset: AtlasIcons.setOffline,
      title: l10n.characterSaveIssueTitle,
      message: saveIssueMessage(l10n, issue),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(popupContext, _Choice.discard),
          child: Text(l10n.characterSaveDiscard),
        ),
        AtlasPopupButton(text: l10n.commonRetry, onPressed: () => Navigator.pop(popupContext, _Choice.retry)),
      ],
    ),
  );
  if (choice == null) return; // deciderà dopo: resta nell'elenco
  await issues.remove(issue);
  // Se fallisce ancora, il salvataggio registra un avviso nuovo: non si perde.
  if (choice == _Choice.retry) {
    // Creazione non salvata (F5.3): si riscrive tutto il personaggio.
    await (issue.isNew ? saver.create(issue.after) : saver.save(issue.before, issue.after));
  }
}
