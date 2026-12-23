// ELIMINAZIONE INTERROTTA (22/12/2026) — contenuto della pagina "Crea username" quando
// l'eliminazione dell'account si è fermata tra il profilo e l'account (segno in
// ../../data/deletion_marker.dart). Spiega cosa è successo e riusa IDENTICO il riquadro
// "Elimina account" delle Impostazioni (password o Google, conferma, stessi passi).
// In alternativa "Tengo l'account": toglie il segno e torna la scelta dell'username.
// "Esci" resta sotto, nella pagina. Se il testo va cambiato: deletionInterrupted* nei
// file di traduzione.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../settings/domain/account_access.dart';
import '../../../settings/presentation/widgets/account/delete_account_section.dart';
import '../../providers/access_provider.dart';
import '../../providers/deletion_pending_provider.dart';

class InterruptedDeletionCard extends ConsumerWidget {
  const InterruptedDeletionCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(userChangesProvider).value;
    final ids = user?.providerData.map((p) => p.providerId).toList() ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.deletionInterruptedTitle,
          style: AtlasText.cardTitle.withTitleFont(context).copyWith(color: context.atlas.textPrimary),
        ),
        const SizedBox(height: AtlasSpacing.md),
        AtlasErrorBox(key: const Key('deletion-interrupted'), message: l10n.deletionInterruptedBody, info: true),
        const SizedBox(height: AtlasSpacing.md),
        DeleteAccountSection(hasPassword: hasPasswordAccess(ids)),
        const SizedBox(height: AtlasSpacing.sm),
        TextButton(
          key: const Key('deletion-interrupted-keep'),
          onPressed: () async {
            await ref.read(deletionMarkerProvider).clear();
            ref.invalidate(deletionPendingProvider);
          },
          child: Text(l10n.deletionInterruptedKeep, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}
