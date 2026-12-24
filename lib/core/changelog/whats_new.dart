// "Cosa c'è di nuovo" (come AmaterasuTrip): dopo un aggiornamento le novità della
// versione installata compaiono UNA volta sola, nella lingua dell'app.
// Dal 09/12/2026 (DA-CONFERMARE 22, ok del proprietario) le presenta Lucien nel suo
// fumetto (features/mascot/presentation/lucien_news.dart), dopo la guida e mai insieme.
// Correzione dello stesso giorno: la versione si segna come vista SOLO quando l'utente
// chiude o salta il fumetto (dismiss), non più al primo disegno della Home: prima, se in
// quell'istante l'account stava ancora caricando, le Novità si perdevano.
// Alla prima installazione non mostra nulla (ricorda solo la versione).
// La regola è in decideWhatsNew (pura, coperta da test/whats_new_test.dart).
// WhatsNewGate controlla anche la nuova versione del sito al ritorno sulla scheda.
// 24/12/2026: il fumetto compare solo se c'è una funzione o un contenuto nuovo, e con più
// versioni saltate uno solo (news_rule.dart). Se non c'è niente da presentare la versione
// si segna vista subito, in silenzio: le righe restano nell'elenco Novità.
import 'package:flutter/material.dart';
import '../widgets/icons/atlas_icon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/l10n_extension.dart';
import '../widgets/feedback/atlas_popup.dart';
import '../update/update_notice.dart';
import '../utils/app_info.dart';
import 'changelog.dart';
import 'news_rule.dart';

/// Ultima versione di cui l'utente ha visto le novità (salvata sul dispositivo).
const String whatsNewStorageKey = 'whats_new_last_version';

/// true = mostrare le novità. [lastSeen] null = prima installazione → no.
bool decideWhatsNew({required String? lastSeen, required String current}) {
  return lastSeen != null && lastSeen != current;
}

/// Versione installata (sostituibile nei test).
final currentVersionProvider = FutureProvider<String>((ref) async => (await AppInfo.info).version);

/// Novità da presentare adesso (null = niente). Le mostra Lucien; [dismiss] le segna viste.
final whatsNewProvider = AsyncNotifierProvider<WhatsNewController, ChangelogEntry?>(WhatsNewController.new);

class WhatsNewController extends AsyncNotifier<ChangelogEntry?> {
  @override
  Future<ChangelogEntry?> build() async {
    final prefs = await SharedPreferences.getInstance();
    final current = await ref.watch(currentVersionProvider.future);
    final lastSeen = prefs.getString(whatsNewStorageKey);
    // Prima installazione: si ricorda la versione, nessuna novità da mostrare.
    if (lastSeen == null) await prefs.setString(whatsNewStorageKey, current);
    if (!decideWhatsNew(lastSeen: lastSeen, current: current)) return null;
    final entries = await ref.watch(changelogProvider.future);
    final news = newsToShow(entries, lastSeen: lastSeen!, current: current);
    // Solo correzioni o lavori interni: niente fumetto, versione vista.
    if (news == null) await prefs.setString(whatsNewStorageKey, current);
    return news;
  }

  /// L'utente ha chiuso o saltato il fumetto: la versione è vista.
  Future<void> dismiss() async {
    final shown = state.value;
    state = const AsyncData(null);
    if (shown == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(whatsNewStorageKey, await ref.read(currentVersionProvider.future));
  }

  /// Modalità sviluppatore: rivedere il fumetto con [entry] (non segna niente).
  void preview(ChangelogEntry entry) => state = AsyncData(entry);
}

/// Pannello semplice con le novità di [entry] (resta per chi lo usa fuori dalla Home).
Future<void> showWhatsNewDialog(BuildContext context, ChangelogEntry entry) {
  final l10n = context.l10n;
  final lines = entry.linesFor(Localizations.localeOf(context).languageCode);
  return showAtlasPopup<void>(
    context,
    (popupContext) => AtlasPopup(
      iconAsset: AtlasIcons.setNews,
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

/// Avvolge la Home: al ritorno sulla scheda controlla se c'è una nuova versione del sito.
class WhatsNewGate extends ConsumerStatefulWidget {
  const WhatsNewGate({super.key, required this.child, this.showUpdates = true});
  final Widget child;
  final bool showUpdates; // Notifiche > Nuova versione disponibile (sito)

  @override
  ConsumerState<WhatsNewGate> createState() => _WhatsNewGateState();
}

class _WhatsNewGateState extends ConsumerState<WhatsNewGate> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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
