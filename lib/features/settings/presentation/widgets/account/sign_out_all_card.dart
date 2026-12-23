// Card "Esci da tutti i dispositivi" (03/12/2026): con conferma, il server annulla
// tutti gli accessi (functions/src/sessions.js), poi si esce anche qui.
// "In arrivo" finché le funzioni sul server non sono pubblicate.
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/config/feature_flags.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../../../auth/data/server_functions.dart';
import '../../../../auth/providers/auth_controller.dart';
import 'unsynced_logout.dart';

class SignOutAllCard extends ConsumerWidget {
  const SignOutAllCard({super.key});

  Future<void> _run(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final controller = ref.read(authControllerProvider);
    final ok = await showAtlasConfirm(
      context,
      iconAsset: AtlasIcons.setSignOutAll,
      title: l10n.accountSignOutAllTitle,
      message: l10n.accountSignOutAllBody,
      confirmText: l10n.accountSignOutAllConfirm,
      destructive: true,
    );
    // F5.2: avviso se ci sono modifiche non ancora online (unsynced_logout.dart).
    if (!ok || !context.mounted || !await confirmUnsyncedLogout(context, controller)) return;
    try {
      await ServerFunctions().revokeSessions();
      await controller.logout();
    } on FirebaseFunctionsException {
      if (context.mounted) await showAtlasMessage(context, l10n.accountErrGeneric);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AtlasSettingsCard(
      iconAsset: AtlasIcons.setSignOutAll,
      title: l10n.accountSignOutAll,
      subtitle: l10n.accountSignOutAllSubtitle,
      comingSoon: !FeatureFlags.serverFunctionsPublished,
      comingSoonMessage: l10n.accountSignOutAllComingSoon,
      onTap: () => _run(context, ref),
    );
  }
}
