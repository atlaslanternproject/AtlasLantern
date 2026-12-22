// Logo in Informazioni (03/12/2026, richiesta del 04/12: sul logo, non più su
// "Team AtlasLantern"): 7 tocchi di fila (a meno di [_gap] l'uno dall'altro)
// chiedono la modalità sviluppatore. Avvolge [child] (il logo).
// - Funzioni del server non ancora pubblicate → messaggio "in arrivo";
// - altrimenti il SERVER decide (devModeCheck): solo il proprietario la apre.
// Nessun controllo dell'email nell'app: decide sempre il server.
import 'package:flutter/material.dart';
import '../../../../../core/widgets/icons/atlas_icon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../../app/app_routes.dart';
import '../../../../../core/config/feature_flags.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../../core/widgets/feedback/coming_soon.dart';
import '../../../../auth/data/server_functions.dart';
import '../../../provider/dev_mode_provider.dart';

const int devModeTaps = 7;
const Duration _gap = Duration(seconds: 2);

class DevModeTap extends ConsumerStatefulWidget {
  const DevModeTap({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<DevModeTap> createState() => _DevModeTapState();
}

class _DevModeTapState extends ConsumerState<DevModeTap> {
  int _taps = 0;
  DateTime? _last;

  Future<void> _tap() async {
    final now = DateTime.now();
    _taps = (_last != null && now.difference(_last!) < _gap) ? _taps + 1 : 1;
    _last = now;
    if (_taps < devModeTaps) return;
    _taps = 0;
    final l10n = context.l10n;
    if (ref.read(devModeProvider).enabled) {
      context.push(AppRoutes.developer);
      return;
    }
    if (!FeatureFlags.serverFunctionsPublished) {
      await showComingSoon(context, message: l10n.devModeComingSoon);
      return;
    }
    bool allowed;
    try {
      allowed = await ServerFunctions().devModeAllowed();
    } catch (_) {
      allowed = false;
    }
    if (!mounted) return;
    if (!allowed) {
      await showAtlasMessage(context, l10n.devModeDenied, iconAsset: AtlasIcons.setSecurity);
      return;
    }
    ref.read(devModeProvider.notifier).enable();
    context.push(AppRoutes.developer);
  }

  @override
  Widget build(BuildContext context) {
    // Nessun suono o effetto: per chi non lo sa è un logo normale.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _tap,
      child: widget.child,
    );
  }
}
