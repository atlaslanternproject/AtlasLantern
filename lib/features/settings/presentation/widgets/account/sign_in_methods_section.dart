// Card "Metodi di accesso" (03/12/2026): Email e password, Google, Discord.
// - Aggiungi: Google con la sua finestra; la password con add_password_form.dart;
// - Rimuovi: con conferma, MAI l'ultimo metodo (canRemoveMethod);
// - Discord: "in arrivo" finché la funzione sul server non è pubblicata.
// Se il metodo è già di un altro profilo Atlas: messaggio chiaro (AtlasErrorBox).
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../auth/providers/auth_provider.dart';
import '../../../domain/account_access.dart';
import 'account_method_message.dart';
import 'add_password_form.dart';
import 'sign_in_method_row.dart';

class SignInMethodsSection extends ConsumerStatefulWidget {
  const SignInMethodsSection({super.key, required this.user});
  final User user;

  @override
  ConsumerState<SignInMethodsSection> createState() => _SignInMethodsSectionState();
}

class _SignInMethodsSectionState extends ConsumerState<SignInMethodsSection> {
  AccountMethodError? _error;
  String? _code;
  bool _addingPassword = false;

  List<String> get _ids => widget.user.providerData.map((p) => p.providerId).toList();

  Future<void> _run(Future<bool> Function() action, String doneMessage) async {
    setState(() => _error = null);
    try {
      final done = await action();
      if (done && mounted) await showAtlasMessage(context, doneMessage);
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() {
          _error = accountMethodErrorFromCode(e.code);
          _code = 'auth/${e.code}';
        });
      }
    }
  }

  Future<void> _remove(String providerId, String name) async {
    final l10n = context.l10n;
    final ok = await showAtlasConfirm(
      context,
      icon: Icons.link_off,
      title: l10n.accountMethodRemoveTitle(name),
      message: l10n.accountMethodRemoveBody(name),
      confirmText: l10n.accountMethodRemove,
      destructive: true,
    );
    if (!ok) return;
    final repo = ref.read(accountMethodsRepositoryProvider);
    await _run(() async {
      await repo.unlink(providerId);
      return true;
    }, l10n.accountMethodRemoved(name));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ids = _ids;
    final repo = ref.read(accountMethodsRepositoryProvider);
    final hasPassword = hasPasswordAccess(ids);
    final hasGoogle = hasGoogleAccess(ids);
    final canRemove = canRemoveMethod(ids);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SignInMethodRow(
          icon: Icons.mail_outline,
          name: l10n.accountLinkedEmail,
          linked: hasPassword,
          canRemove: canRemove,
          onAdd: () => setState(() => _addingPassword = !_addingPassword),
          onRemove: () => _remove(passwordProviderId, l10n.accountLinkedEmail),
        ),
        if (_addingPassword && !hasPassword)
          AddPasswordForm(onDone: () => setState(() => _addingPassword = false)),
        SignInMethodRow(
          icon: Icons.g_mobiledata,
          name: l10n.accountLinkedGoogle,
          linked: hasGoogle,
          canRemove: canRemove,
          onAdd: () => _run(repo.linkGoogle, l10n.accountMethodAdded(l10n.accountLinkedGoogle)),
          onRemove: () => _remove(googleProviderId, l10n.accountLinkedGoogle),
        ),
        // Discord: serve la funzione sul server (functions/), poi si attiva.
        SignInMethodRow(
          icon: Icons.forum_outlined,
          name: l10n.accountLinkedDiscord,
          linked: false,
          canRemove: false,
          comingSoon: true,
        ),
        if (!canRemove)
          Padding(
            padding: const EdgeInsets.only(top: AtlasSpacing.xs),
            child: AtlasErrorBox(message: l10n.accountMethodLast, info: true),
          ),
        if (_error != null) ...[
          const SizedBox(height: AtlasSpacing.sm),
          AtlasErrorBox(message: accountMethodMessage(context, _error!), code: _code),
        ],
      ],
    );
  }
}
