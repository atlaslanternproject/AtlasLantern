// Novità presentate da Lucien (09/12/2026, ok del proprietario in DA-CONFERMARE 22):
// una volta per versione, nel fumetto, con "Salta" e "Avanti, avventuriero!". Le righe
// sono quelle del changelog (assets/changelog/changelog.json), scritte a mano: Lucien
// non aggiunge niente di suo. Chiudere o saltare segna la versione come vista
// (WhatsNewController.dismiss). Compare dopo la guida, mai insieme (lucien_guide_gate.dart).
// Se il testo è troppo lungo: la scena scorre (LucienScene).
import 'package:flutter/material.dart';
import '../../../core/changelog/changelog.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../core/widgets/mascot/atlas_speech_bubble.dart';
import '../../../core/widgets/mascot/lucien_mood.dart';
import 'lucien_scene.dart';

class LucienNews extends StatelessWidget {
  const LucienNews({super.key, required this.entry, required this.onDone});

  final ChangelogEntry entry;

  /// "Salta" o "Avanti": in tutti e due i casi le novità sono viste.
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lines = entry.linesFor(Localizations.localeOf(context).languageCode);
    final text = [
      l10n.whatsNewTitle(entry.version),
      l10n.newsIntro,
      for (final line in lines) '• $line',
    ].join('\n\n');
    return LucienScene(
      mood: LucienMoods.library,
      bubble: AtlasSpeechBubble(
        speaker: l10n.mascotName,
        text: text,
        actions: [
          TextButton(key: const Key('news-skip'), onPressed: onDone, child: Text(l10n.newsSkip)),
          AtlasPopupButton(key: const Key('news-ok'), text: l10n.whatsNewClose, onPressed: onDone),
        ],
      ),
    );
  }
}
