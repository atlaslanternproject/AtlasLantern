// COMPENDIO — ricerca senza risultati (mascotte_v3, 09/12/2026): lo dice Lucien confuso.
// UNICO messaggio per la ricerca della Biblioteca e per quella delle sottopagine
// (22/12/2026, estratto da compendium_home_page.dart senza cambiarlo).
// Se Lucien è troppo grande: cambiare _size.
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/widgets/mascot/atlas_mascot.dart';
import '../../../core/widgets/mascot/atlas_speech_bubble.dart';
import '../../../core/widgets/mascot/lucien_mood.dart';

const double _size = 96;

class CompendiumSearchEmpty extends StatelessWidget {
  const CompendiumSearchEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(key: const Key('search-empty'), crossAxisAlignment: CrossAxisAlignment.end, children: [
      const AtlasMascot(mood: LucienMoods.searchEmpty, size: _size),
      Expanded(child: AtlasSpeechBubble(speaker: l10n.mascotName, text: l10n.compSearchEmpty)),
    ]);
  }
}
