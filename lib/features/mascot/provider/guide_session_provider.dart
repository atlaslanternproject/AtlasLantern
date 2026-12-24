// Guide di Lucien — scelte che valgono SOLO fino alla chiusura dell'app (09/12/2026):
// - "Rivedi la guida di questa pagina" (pulsante "?"): la guida riparte anche se vista.
// Dal 24/12/2026 (decisione del proprietario) "Salta" NON è più una scelta di sessione:
// vale come "vista" per sempre, come la fine e "Non mostrare più" (mascot_provider.dart:
// guida iniziale per account, guide delle pagine come suggerimenti "guide:<pagina>").
// Prima "Salta" la chiudeva solo fino alla prossima apertura: era una delle cause per cui
// il tutorial ricompariva a ogni apertura.
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Id della guida iniziale nelle scelte della sessione.
const String startGuideId = 'start';

/// Id salvato per una guida di pagina già vista o da non mostrare più.
String pageGuideSeenId(String page) => 'guide:$page';

class GuideSession {
  const GuideSession({this.replay = const {}});

  /// Guide da rivedere adesso (pulsante "?"), anche se già viste.
  final Set<String> replay;
}

final guideSessionProvider = NotifierProvider<GuideSessionController, GuideSession>(GuideSessionController.new);

class GuideSessionController extends Notifier<GuideSession> {
  @override
  GuideSession build() => const GuideSession();

  void replay(String id) => state = GuideSession(replay: {...state.replay, id});

  void close(String id) => state = GuideSession(replay: {...state.replay}..remove(id));
}
