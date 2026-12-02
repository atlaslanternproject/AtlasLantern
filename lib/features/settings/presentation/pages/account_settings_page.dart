// Sottopagina Impostazioni > Account (come AmaterasuTrip): Email (con stato di
// verifica), Password (cambio sul posto; per chi entra solo con Google un avviso),
// Account collegati, Sessione, Elimina account.
// Elimina account: pronta nel sotto-passo 7 ma "in arrivo" finché le regole
// nuove (S13) non sono pubblicate (FeatureFlags.accountRulesPublished).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/feature_flags.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../../auth/providers/access_provider.dart';
import '../../domain/account_access.dart';
import '../widgets/account/account_info_rows.dart';
import '../widgets/account/change_password_form.dart';
import '../widgets/account/delete_account_section.dart';
import '../widgets/settings_subpage.dart';

class AccountSettingsPage extends ConsumerStatefulWidget {
  const AccountSettingsPage({super.key});

  @override
  ConsumerState<AccountSettingsPage> createState() =>
      _AccountSettingsPageState();
}

class _AccountSettingsPageState extends ConsumerState<AccountSettingsPage> {
  // Una sola card aperta alla volta.
  String? _open;
  void _toggle(String id) => setState(() => _open = _open == id ? null : id);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = ref.watch(userChangesProvider).value;
    final ids = user?.providerData.map((p) => p.providerId).toList() ?? [];
    final email = user?.email ?? '—';
    final verified = user?.emailVerified ?? false;
    return SettingsSubpage(
      title: l10n.settingsAccount,
      subtitle: l10n.settingsAccountSubtitle,
      children: [
        AtlasSettingsCard(
          icon: Icons.alternate_email,
          title: l10n.accountEmail,
          subtitle: '$email · ${verified ? l10n.accountEmailVerified : l10n.accountEmailNotVerified}',
          trailing: Icon(
            verified ? Icons.verified_outlined : Icons.error_outline,
            color: verified ? context.atlas.success : context.atlas.warning,
          ),
        ),
        AtlasSettingsCard(
          icon: Icons.key_outlined,
          title: l10n.accountPassword,
          subtitle: l10n.accountPasswordSubtitle,
          expanded: _open == 'password',
          onTap: () => _toggle('password'),
          children: [
            if (hasPasswordAccess(ids))
              ChangePasswordForm(email: email)
            else
              Text(
                l10n.accountPasswordGoogleOnly,
                style: TextStyle(color: context.atlas.textSecondary),
              ),
          ],
        ),
        AtlasSettingsCard(
          icon: Icons.link,
          title: l10n.accountLinkedAccounts,
          subtitle: l10n.accountLinkedAccountsSubtitle,
          expanded: _open == 'linked',
          onTap: () => _toggle('linked'),
          children: [if (user != null) LinkedAccountsInfo(user: user)],
        ),
        AtlasSettingsCard(
          icon: Icons.devices_outlined,
          title: l10n.accountSession,
          subtitle: l10n.accountSessionSubtitle,
          expanded: _open == 'session',
          onTap: () => _toggle('session'),
          children: [if (user != null) SessionInfo(user: user)],
        ),
        AtlasSettingsCard(
          icon: Icons.delete_outline,
          title: l10n.accountDelete,
          subtitle: l10n.accountDeleteSubtitle,
          // Attiva solo con le regole S13 pubblicate (sotto-passo 7).
          comingSoon: !FeatureFlags.accountRulesPublished,
          expanded: _open == 'delete',
          onTap: () => _toggle('delete'),
          children: [DeleteAccountSection(hasPassword: hasPasswordAccess(ids))],
        ),
      ],
    );
  }
}
