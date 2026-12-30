// CREAZIONE — mettere una bozza nuova al posto di quella che c'è (Casuale, Pronti, Ricomincia):
// se una bozza è già iniziata si chiede prima, perché ne esiste una sola (30/12/2026).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../data/creation_draft_provider.dart';
import '../data/creation_portrait_provider.dart';
import '../domain/creation_draft.dart';

/// true = la bozza ora è [draft]; false = si è scelto di tenere quella di prima.
Future<bool> replaceDraft(BuildContext context, WidgetRef ref, CreationDraft draft) async {
  final l10n = context.l10n;
  final drafts = ref.read(creationDraftProvider.notifier);
  await drafts.loaded;
  final portraits = ref.read(creationPortraitProvider.notifier);
  await portraits.loaded;
  if (!ref.read(creationDraftProvider).isEmpty || ref.read(creationPortraitProvider) != null) {
    if (!context.mounted) return false;
    final ok = await showAtlasConfirm(context,
        title: l10n.creationReplaceTitle, message: l10n.creationReplaceBody, confirmText: l10n.creationReplaceConfirm, destructive: true);
    if (!ok) return false;
  }
  await portraits.set(null);
  await (draft.isEmpty ? drafts.clear() : drafts.update((_) => draft));
  return true;
}
