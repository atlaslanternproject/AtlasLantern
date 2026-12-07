// Sottopagina Impostazioni > Account (completa, 03/12/2026):
// in alto, piccole: data di creazione e ultimo accesso (formato da atlas_formats.dart);
// Email (stato + cambio con nuova verifica), Password (cambio + "Password dimenticata"),
// Metodi di accesso (aggiungi/rimuovi, mai l'ultimo; Discord in arrivo),
// Esci da tutti i dispositivi ("in arrivo": serve la funzione sul server),
// Elimina account (subito, con conferma).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../../auth/data/discord_redirect_startup.dart';
import '../../../auth/providers/access_provider.dart';
import '../../domain/account_access.dart';
import '../../provider/regional_provider.dart';
import '../widgets/account/change_email_form.dart';
import '../widgets/account/change_password_form.dart';
import '../widgets/account/delete_account_section.dart';
import '../widgets/account/sign_in_methods_section.dart';
import '../widgets/account/sign_out_all_card.dart';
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
  void initState() {
    super.initState();
    // Ritorno da Discord (collegamento): si apre la card dei metodi con l'esito.
    if (pendingDiscordError != null || discordJustLinked) _open = 'linked';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = ref.watch(userChangesProvider).value;
    final ids = user?.providerData.map((p) => p.providerId).toList() ?? [];
    final email = user?.email ?? '—';
    final verified = user?.emailVerified ?? false;
    final formats = ref.watch(atlasFormatsProvider);
    String date(DateTime? d) => d == null ? '—' : formats.date(d);
    return SettingsSubpage(
      title: l10n.settingsAccount,
      subtitle: l10n.settingsAccountSubtitle,
      children: [
        if (user != null)
          Text(
            l10n.accountDates(date(user.metadata.creationTime),
                date(user.metadata.lastSignInTime)),
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: context.atlas.textMuted),
          ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setEmail,
          title: l10n.accountEmail,
          subtitle: '$email · ${verified ? l10n.accountEmailVerified : l10n.accountEmailNotVerified}',
          expanded: _open == 'email',
          onTap: () => _toggle('email'),
          children: [
            ChangeEmailForm(currentEmail: user?.email, hasPassword: hasPasswordAccess(ids)),
          ],
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setPassword,
          title: l10n.accountPassword,
          subtitle: l10n.accountPasswordSubtitle,
          expanded: _open == 'password',
          onTap: () => _toggle('password'),
          children: [
            if (hasPasswordAccess(ids))
              ChangePasswordForm(email: email)
            else
              AtlasErrorBox(message: l10n.accountEmailNeedsPassword, info: true),
          ],
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setSignInMethods,
          title: l10n.accountLinkedAccounts,
          subtitle: l10n.accountLinkedAccountsSubtitle,
          expanded: _open == 'linked',
          onTap: () => _toggle('linked'),
          children: [if (user != null) SignInMethodsSection(user: user)],
        ),
        // Serve la funzione sul server (revoca degli accessi): sign_out_all_card.dart.
        const SignOutAllCard(),
        // Icona "elimina account": manca tra quelle del proprietario (per ora Flutter).
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setDeleteAccount,
          title: l10n.accountDelete,
          subtitle: l10n.accountDeleteSubtitle,
          expanded: _open == 'delete',
          onTap: () => _toggle('delete'),
          children: [DeleteAccountSection(hasPassword: hasPasswordAccess(ids))],
        ),
      ],
    );
  }
}
