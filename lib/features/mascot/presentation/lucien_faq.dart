// Domande frequenti presentate da Lucien (09/12/2026, richiesta del proprietario):
// toccando una domanda compare Lucien con il fumetto della guida (LucienScene +
// AtlasSpeechBubble, gli stessi componenti) e la risposta.
// - Il testo compare un po' alla volta, come se parlasse; un tocco lo mostra tutto,
//   un altro tocco chiude. Con "Riduci animazioni" o la lettura dello schermo: tutto subito.
// - Risposte lunghe divise in battute (domain/battute.dart) con "Avanti".
// - In cima al fumetto la DOMANDA (22/12/2026): resta visibile in tutte le battute.
// - Prima della risposta una frase d'apertura fissa nello stile di Lucien (faqLucienOpen1..4),
//   scelta in base al numero della domanda: niente testi generati.
// Velocità: _msPerChar qui sotto.
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../core/widgets/mascot/atlas_speech_bubble.dart';
import '../../../core/widgets/mascot/lucien_mood.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/battute.dart';
import 'lucien_scene.dart';

const int _msPerChar = 22;

List<String> _openers(AppLocalizations l) =>
    [l.faqLucienOpen1, l.faqLucienOpen2, l.faqLucienOpen3, l.faqLucienOpen4];

/// Apre Lucien con la domanda [question] e la sua risposta [answer] (domanda numero [index]).
Future<void> showLucienAnswer(
  BuildContext context, {
  required String question,
  required String answer,
  required int index,
}) {
  final l = context.l10n;
  final parts = splitBattute(answer);
  parts[0] = '${_openers(l)[index % 4]} ${parts[0]}';
  return showGeneralDialog(
    context: context,
    barrierLabel: l.mascotName,
    barrierColor: Colors.transparent,
    pageBuilder: (context, _, _) => LucienAnswer(question: question, parts: parts),
  );
}

class LucienAnswer extends StatefulWidget {
  const LucienAnswer({super.key, required this.question, required this.parts});
  final String question;
  final List<String> parts;

  @override
  State<LucienAnswer> createState() => _LucienAnswerState();
}

class _LucienAnswerState extends State<LucienAnswer> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  int _part = 0;
  int _chars = 0;

  String get _text => widget.parts[_part];
  bool get _typing => _chars < _text.length;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_ticker.isActive && _part == 0 && _chars == 0) _start();
  }

  void _start() {
    final still = MediaQuery.disableAnimationsOf(context) || MediaQuery.accessibleNavigationOf(context);
    if (still) {
      _chars = _text.length;
      return;
    }
    _chars = 0;
    _ticker
      ..stop()
      ..start();
  }

  void _tick(Duration t) {
    final n = (t.inMilliseconds ~/ _msPerChar).clamp(0, _text.length);
    if (n != _chars) setState(() => _chars = n);
    if (n >= _text.length) _ticker.stop();
  }

  void _showAll() {
    _ticker.stop();
    setState(() => _chars = _text.length);
  }

  void _next() => setState(() {
        _part++;
        _start();
      });

  void _close() => Navigator.of(context).pop();

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final last = _part == widget.parts.length - 1;
    return GestureDetector(
      key: const Key('faq-lucien'),
      behavior: HitTestBehavior.opaque,
      // Primo tocco: tutto il testo; secondo tocco: chiude.
      onTap: _typing ? _showAll : _close,
      child: LucienScene(
        mood: LucienMood.neutro,
        bubble: AtlasSpeechBubble(
          speaker: l.mascotName,
          // La domanda, sempre in cima: si legge anche dopo "Avanti".
          header: Text(
            widget.question,
            key: const Key('faq-question'),
            style: AtlasText.body.copyWith(color: context.atlas.textSecondary, fontWeight: FontWeight.bold),
          ),
          text: _text,
          visibleChars: _chars,
          footer: widget.parts.length > 1 ? Text(l.faqLucienPart(_part + 1, widget.parts.length)) : null,
          actions: [
            AtlasPopupButton(
              key: const Key('faq-next'),
              text: last ? l.pageGuideDone : l.guideNext,
              onPressed: _typing ? _showAll : (last ? _close : _next),
            ),
          ],
        ),
      ),
    );
  }
}
