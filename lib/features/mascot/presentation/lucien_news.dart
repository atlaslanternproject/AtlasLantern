// Novità presentate da Lucien (09/12/2026, ok del proprietario in DA-CONFERMARE 22):
// una volta per versione, nel fumetto, con "Salta" e "Avanti". Le righe sono quelle del
// changelog (assets/changelog/changelog.json), scritte a mano: Lucien non aggiunge niente
// di suo. Chiudere o saltare segna la versione come vista (WhatsNewController.dismiss).
// Compare dopo la guida, mai insieme (lucien_guide_gate.dart).
// Prove del 09/12/2026: sul telefono il fumetto era troppo alto e il testo usciva in alto.
// Ora le novità sono divise in pezzi (titolo e presentazione, poi una riga alla volta; le
// righe lunghe in battute, domain/battute.dart) con "Avanti" e il numero del pezzo,
// come le domande frequenti: il fumetto resta piccolo, dentro lo schermo, Lucien accanto.
import 'package:flutter/material.dart';
import '../../../core/changelog/changelog.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../core/widgets/mascot/atlas_speech_bubble.dart';
import '../../../core/widgets/mascot/lucien_mood.dart';
import '../domain/battute.dart';
import 'lucien_scene.dart';

/// Pezzi delle Novità: il primo con titolo e presentazione, poi le righe una alla volta.
List<String> newsParts(String title, String intro, List<String> lines) {
  final pieces = [for (final l in lines) ...splitBattute('• $l')];
  if (pieces.isEmpty) return ['$title\n\n$intro'];
  // Primo pezzo solo titolo e presentazione: sul telefono piccolo restava troppo alto.
  return ['$title\n\n$intro', ...pieces];
}

class LucienNews extends StatefulWidget {
  const LucienNews({super.key, required this.entry, required this.onDone});

  final ChangelogEntry entry;

  /// "Salta" o l'ultimo "Avanti": in tutti e due i casi le novità sono viste.
  final VoidCallback onDone;

  @override
  State<LucienNews> createState() => _LucienNewsState();
}

class _LucienNewsState extends State<LucienNews> {
  int _part = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final parts = newsParts(
      l10n.whatsNewTitle(widget.entry.version),
      l10n.newsIntro,
      widget.entry.linesFor(Localizations.localeOf(context).languageCode),
    );
    final last = _part >= parts.length - 1;
    return LucienScene(
      mood: LucienMoods.library,
      bubble: AtlasSpeechBubble(
        speaker: l10n.mascotName,
        text: parts[_part.clamp(0, parts.length - 1)],
        footer: parts.length > 1 ? Text(l10n.faqLucienPart(_part + 1, parts.length)) : null,
        actions: [
          TextButton(key: const Key('news-skip'), onPressed: widget.onDone, child: Text(l10n.newsSkip)),
          last
              ? AtlasPopupButton(key: const Key('news-ok'), text: l10n.whatsNewClose, onPressed: widget.onDone)
              : AtlasPopupButton(
                  key: const Key('news-next'),
                  text: l10n.guideNext,
                  onPressed: () => setState(() => _part++),
                ),
        ],
      ),
    );
  }
}
