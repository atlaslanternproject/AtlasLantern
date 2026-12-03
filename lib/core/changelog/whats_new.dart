// "Cosa c'è di nuovo" (come AmaterasuTrip): dopo un aggiornamento mostra UNA volta
// sola le novità della versione installata, nella lingua dell'app.
// Alla prima installazione non mostra nulla (ricorda solo la versione).
// La regola è in decideWhatsNew (pura, coperta da test/whats_new_test.dart).
// 03/12/2026 (Impostazioni > Notifiche): [show] false = ricorda la versione ma non
// mostra nulla; il gate controlla anche la nuova versione del sito al ritorno
// sulla scheda (update_notice.dart).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/l10n_extension.dart';
import '../widgets/feedback/atlas_popup.dart';
import '../update/update_notice.dart';
import '../utils/app_info.dart';
import 'changelog.dart';

/// Ultima versione di cui l'utente ha visto le novità (salvata sul dispositivo).
const String whatsNewStorageKey = 'whats_new_last_version';

/// true = mostrare il pannello. [lastSeen] null = prima installazione → no.
bool decideWhatsNew({required String? lastSeen, required String current}) {
  return lastSeen != null && lastSeen != current;
}

/// Controlla una volta e, se serve, mostra il pannello. Da chiamare dopo il
/// primo disegno della Home (vedi WhatsNewGate).
Future<void> checkWhatsNew(BuildContext context, WidgetRef ref, {bool enabled = true}) async {
  final prefs = await SharedPreferences.getInstance();
  final current = (await AppInfo.info).version;
  final show = decideWhatsNew(
    lastSeen: prefs.getString(whatsNewStorageKey),
    current: current,
  );
  await prefs.setString(whatsNewStorageKey, current);
  if (!enabled || !show || !context.mounted) return;
  final entries = await ref.read(changelogProvider.future);
  final entry = entries.where((e) => e.version == current).firstOrNull;
  if (entry == null || !context.mounted) return;
  await showWhatsNewDialog(context, entry);
}

Future<void> showWhatsNewDialog(BuildContext context, ChangelogEntry entry) {
  final l10n = context.l10n;
  final lines = entry.linesFor(Localizations.localeOf(context).languageCode);
  return showAtlasPopup<void>(
    context,
    (popupContext) => AtlasPopup(
      icon: Icons.new_releases_outlined,
      title: l10n.whatsNewTitle(entry.version),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [for (final line in lines) Text('• $line\n')],
      ),
      actions: [
        AtlasPopupButton(
          text: l10n.whatsNewClose,
          onPressed: () => Navigator.pop(popupContext),
        ),
      ],
    ),
  );
}

/// Avvolge la Home: dopo il primo disegno controlla le novità una volta.
class WhatsNewGate extends ConsumerStatefulWidget {
  const WhatsNewGate({
    super.key,
    required this.child,
    this.showWhatsNew = true,
    this.showUpdates = true,
  });
  final Widget child;
  final bool showWhatsNew; // Notifiche > Novità dopo un aggiornamento
  final bool showUpdates; // Notifiche > Nuova versione disponibile (sito)

  @override
  ConsumerState<WhatsNewGate> createState() => _WhatsNewGateState();
}

class _WhatsNewGateState extends ConsumerState<WhatsNewGate> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) checkWhatsNew(context, ref, enabled: widget.showWhatsNew);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && widget.showUpdates && mounted) {
      checkForUpdate(context);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
