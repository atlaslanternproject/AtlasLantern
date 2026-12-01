// Contenuto (sola lettura) delle card "Account collegati" e "Sessione":
// metodi di accesso attivi (email e password, Google) e date dell'account.
// In AmaterasuTrip queste card sono ancora vuote: qui mostrano almeno le informazioni.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../domain/account_access.dart';

/// Una riga "etichetta → valore" con icona.
class AccountInfoRow extends StatelessWidget {
  const AccountInfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.active = true,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AtlasSpacing.sm),
      child: Row(
        children: [
          Icon(icon,
              size: 20,
              color: active ? context.atlas.primary : context.atlas.textMuted),
          const SizedBox(width: AtlasSpacing.sm),
          Expanded(
            child: Text(label,
                style: text.bodyMedium
                    ?.copyWith(color: context.atlas.textPrimary)),
          ),
          Text(value,
              style: text.bodySmall?.copyWith(color: context.atlas.textMuted)),
        ],
      ),
    );
  }
}

/// Metodi di accesso collegati all'account.
class LinkedAccountsInfo extends StatelessWidget {
  const LinkedAccountsInfo({super.key, required this.user});
  final User user;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ids = user.providerData.map((p) => p.providerId).toList();
    String state(bool on) =>
        on ? l10n.accountLinkedActive : l10n.accountLinkedNotActive;
    return Column(children: [
      AccountInfoRow(
        icon: Icons.mail_outline,
        label: l10n.accountLinkedEmail,
        value: state(hasPasswordAccess(ids)),
        active: hasPasswordAccess(ids),
      ),
      AccountInfoRow(
        icon: Icons.g_mobiledata,
        label: l10n.accountLinkedGoogle,
        value: state(hasGoogleAccess(ids)),
        active: hasGoogleAccess(ids),
      ),
    ]);
  }
}

/// Ultimo accesso e creazione dell'account (date nella lingua dell'app).
class SessionInfo extends StatelessWidget {
  const SessionInfo({super.key, required this.user});
  final User user;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    String date(DateTime? d) => d == null
        ? '—'
        : DateFormat.yMMMd(locale).add_Hm().format(d.toLocal());
    return Column(children: [
      AccountInfoRow(
        icon: Icons.login,
        label: l10n.accountSessionLastSignIn,
        value: date(user.metadata.lastSignInTime),
      ),
      AccountInfoRow(
        icon: Icons.cake_outlined,
        label: l10n.accountSessionCreated,
        value: date(user.metadata.creationTime),
      ),
    ]);
  }
}
