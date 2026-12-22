// Card "Metodi di accesso" (03/12/2026): Email e password, Google, Discord.
// - Aggiungi: Google con la sua finestra; la password con add_password_form.dart;
// - Rimuovi: con conferma, MAI l'ultimo metodo (canRemoveMethod);
// - Discord: tramite il server (discord_start.dart, server_functions.dart);
//   "in arrivo" finché la funzione non è pubblicata (discordAvailable).
// Se il metodo è già di un altro profilo Atlas: messaggio chiaro (AtlasErrorBox).
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../../../core/widgets/icons/atlas_icon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/widgets/icons/atlas_brand_logos.dart';
import '../../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../auth/data/discord_oauth.dart';
import '../../../../auth/data/discord_redirect_startup.dart';
import '../../../../auth/data/discord_start.dart';
import '../../../../auth/data/server_functions.dart';
import '../../../../auth/presentation/discord_error_message.dart';
import '../../../../auth/providers/auth_provider.dart';
import '../../../../auth/providers/discord_provider.dart';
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
  String? _discordError;
  bool _addingPassword = false;

  @override
  void initState() {
    super.initState();
    // Esito del ritorno da Discord (collegamento), mostrato una volta sola.
    _discordError = pendingDiscordError;
    pendingDiscordError = null;
    if (discordJustLinked) {
      discordJustLinked = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final l10n = context.l10n;
        showAtlasMessage(context, l10n.accountMethodAdded(l10n.accountLinkedDiscord));
      });
    }
  }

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
    } on FirebaseFunctionsException catch (e) {
      if (mounted) setState(() => _discordError = 'functions/${e.message ?? e.code}');
    }
  }

  /// [providerId] = metodo di Firebase, oppure discordMethodId (scollega il server).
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
      if (providerId == discordMethodId) {
        await ServerFunctions().discordUnlink();
        await widget.user.getIdToken(true); // toglie "discord: true"
        ref.invalidate(discordLinkedProvider);
      } else {
        await repo.unlink(providerId);
      }
      return true;
    }, l10n.accountMethodRemoved(name));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final discordLinked = ref.watch(discordLinkedProvider).value ?? false;
    // Discord conta come metodo (per "mai l'ultimo").
    final ids = [..._ids, if (discordLinked) discordMethodId];
    final repo = ref.read(accountMethodsRepositoryProvider);
    final hasPassword = hasPasswordAccess(ids);
    final hasGoogle = hasGoogleAccess(ids);
    final canRemove = canRemoveMethod(ids);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SignInMethodRow(
          iconAsset: AtlasIcons.setEmail,
          name: l10n.accountLinkedEmail,
          linked: hasPassword,
          canRemove: canRemove,
          onAdd: () => setState(() => _addingPassword = !_addingPassword),
          onRemove: () => _remove(passwordProviderId, l10n.accountLinkedEmail),
        ),
        if (_addingPassword && !hasPassword)
          AddPasswordForm(onDone: () => setState(() => _addingPassword = false)),
        SignInMethodRow(
          logoAsset: AtlasBrandLogos.google,
          name: l10n.accountLinkedGoogle,
          linked: hasGoogle,
          canRemove: canRemove,
          onAdd: () => _run(repo.linkGoogle, l10n.accountMethodAdded(l10n.accountLinkedGoogle)),
          onRemove: () => _remove(googleProviderId, l10n.accountLinkedGoogle),
        ),
        // Discord: serve la funzione sul server (functions/), poi si attiva.
        SignInMethodRow(
          logoAsset: AtlasBrandLogos.discordBlurple,
          name: l10n.accountLinkedDiscord,
          linked: discordLinked,
          canRemove: canRemove,
          comingSoon: !discordAvailable,
          onAdd: () => startDiscord(DiscordMode.link),
          onRemove: () => _remove(discordMethodId, l10n.accountLinkedDiscord),
        ),
        if (!canRemove)
          Padding(
            padding: const EdgeInsets.only(top: AtlasSpacing.xs),
            child: AtlasErrorBox(message: l10n.accountMethodLast, info: true),
          ),
        if (_discordError != null) ...[
          const SizedBox(height: AtlasSpacing.sm),
          AtlasErrorBox(
              message: discordErrorMessage(context, _discordError!), code: _discordError),
        ],
        if (_error != null) ...[
          const SizedBox(height: AtlasSpacing.sm),
          AtlasErrorBox(message: accountMethodMessage(context, _error!), code: _code),
        ],
      ],
    );
  }
}
