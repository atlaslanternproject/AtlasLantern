// Guide di Lucien — scelte che valgono SOLO fino alla chiusura dell'app (09/12/2026):
// - "Salta": la guida si chiude e torna alla prossima apertura dell'app;
// - "Rivedi la guida di questa pagina" (pulsante "?"): la guida riparte anche se vista.
// "Non mostrare più" e la fine della guida invece si salvano (mascot_provider.dart:
// guida iniziale per account, guide delle pagine come suggerimenti "guide:<pagina>").
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Id della guida iniziale nelle scelte della sessione.
const String startGuideId = 'start';

/// Id salvato per una guida di pagina già vista o da non mostrare più.
String pageGuideSeenId(String page) => 'guide:$page';

class GuideSession {
  const GuideSession({this.skipped = const {}, this.replay = const {}});

  final Set<String> skipped;
  final Set<String> replay;
}

final guideSessionProvider = NotifierProvider<GuideSessionController, GuideSession>(GuideSessionController.new);

class GuideSessionController extends Notifier<GuideSession> {
  @override
  GuideSession build() => const GuideSession();

  void skip(String id) => state = GuideSession(skipped: {...state.skipped, id}, replay: {...state.replay}..remove(id));

  void replay(String id) => state = GuideSession(skipped: {...state.skipped}..remove(id), replay: {...state.replay, id});

  void close(String id) => state = GuideSession(skipped: state.skipped, replay: {...state.replay}..remove(id));
}
