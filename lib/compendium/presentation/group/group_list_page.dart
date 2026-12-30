// LISTA DEL GRUPPO (modalità sviluppatore, 08/12/2026): chi può scaricare il
// pacchetto privato del compendio. Aggiunta per username, tolta con un tocco.
// Ogni pulsante = UNA chiamata alla funzione groupMembers (solo il proprietario).
// Errori nel riquadro unico con il perché e cosa fare. Spenta finché
// FeatureFlags.groupListPublished è false (la card la mostra "in arrivo").
// 30/12/2026: sotto l'elenco la card "Contenuti privati su questo dispositivo"
// (private_status_card.dart); se l'account si aggiunge o si toglie da solo, il controllo
// del pacchetto privato riparte subito (checkPrivateNow).
import 'dart:async';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../features/auth/data/server_functions.dart';
import '../../../features/settings/presentation/widgets/settings_subpage.dart';
import '../../../features/settings/data/account_preferences_sync.dart';
import '../../../features/settings/provider/dev_mode_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../providers/compendium_providers.dart';
import 'private_status_card.dart';

class GroupListPage extends ConsumerStatefulWidget {
  const GroupListPage({super.key, this.functions});

  /// Funzioni del server (finte nei test).
  final ServerFunctions? functions;

  @override
  ConsumerState<GroupListPage> createState() => _GroupListPageState();
}

class _GroupListPageState extends ConsumerState<GroupListPage> {
  final _name = TextEditingController();
  List<(String, String)>? _members;
  String? _error;
  String? _code;
  bool _busy = false;

  ServerFunctions get _fn => widget.functions ?? ServerFunctions();

  @override
  void initState() {
    super.initState();
    _run('list');
  }

  Future<void> _run(String action, {String? username, String? uid}) async {
    setState(() => _busy = true);
    try {
      final before = _members;
      final list = await _fn.groupMembers(action, username: username, uid: uid);
      if (!mounted) return;
      // L'account di chi guarda è entrato o uscito dalla lista: si ricontrolla subito.
      final me = ref.read(preferencesUidProvider);
      bool has(List<(String, String)>? l) => l?.any((m) => m.$1 == me) ?? false;
      if (action != 'list' && me != null && has(before) != has(list)) unawaited(checkPrivateNow(ref));
      setState(() {
        _members = list;
        _error = null;
        _code = null;
      });
      if (action == 'add') _name.clear();
    } on FirebaseFunctionsException catch (e) {
      if (mounted) _fail(_message(context.l10n, e.message), 'functions/${e.code}');
    } catch (_) {
      if (mounted) _fail(context.l10n.groupErrGeneric, null);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _fail(String message, String? code) => setState(() {
        _error = message;
        _code = code;
      });

  static String _message(AppLocalizations l10n, String? reason) => switch (reason) {
        'username-not-found' => l10n.groupErrNotFound,
        'bad-username' => l10n.groupErrBadUsername,
        'not-owner' => l10n.groupErrNotOwner,
        _ => l10n.groupErrGeneric,
      };

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!ref.watch(devModeProvider).enabled) {
      return SettingsSubpage(title: l10n.devGroupList, subtitle: l10n.devModeOff, children: const []);
    }
    final members = _members;
    return SettingsSubpage(
      title: l10n.devGroupList,
      subtitle: l10n.devGroupListSubtitle,
      children: [
        Row(children: [
          Expanded(
            child: TextField(
              controller: _name,
              decoration: InputDecoration(hintText: l10n.groupAddHint),
              onSubmitted: (v) => _run('add', username: v),
            ),
          ),
          const SizedBox(width: AtlasLayout.minTouchTarget / 4),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(0, AtlasLayout.minTouchTarget)),
            onPressed: _busy ? null : () => _run('add', username: _name.text),
            child: Text(l10n.groupAdd),
          ),
        ]),
        if (_error case final e?) AtlasErrorBox(message: e, code: _code),
        if (members == null && _busy) const Center(child: CircularProgressIndicator()),
        if (members != null && members.isEmpty)
          Text(l10n.groupEmpty, style: TextStyle(color: context.atlas.textSecondary)),
        for (final (uid, username) in members ?? const <(String, String)>[])
          ListTile(
            minTileHeight: AtlasLayout.minTouchTarget,
            leading: Icon(Icons.person_outline, color: context.atlas.primary),
            title: Text(username, style: TextStyle(color: context.atlas.textPrimary)),
            trailing: IconButton(
              tooltip: l10n.groupRemove(username),
              icon: Icon(Icons.person_remove_outlined, color: context.atlas.error),
              onPressed: _busy ? null : () => _run('remove', uid: uid),
            ),
          ),
        const PrivateStatusCard(),
      ],
    );
  }
}
