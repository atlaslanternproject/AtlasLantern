// Q11-6 — Nome, descrizione e icona di ogni traguardo (testi nei file di traduzione).
// Per cambiare un'icona: _icons qui sotto. Il primo 20 naturale mostra "20" (modello).
import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/achievement.dart';

String achievementName(AppLocalizations l, Achievement a) => switch (a) {
      Achievement.firstNat20 => l.achFirstNat20,
      Achievement.bookworm => l.achBookworm,
      Achievement.guideDone => l.achGuideDone,
      Achievement.firstSession => l.achFirstSession,
      Achievement.heroBorn => l.achHeroBorn,
      Achievement.closeCall => l.achCloseCall,
      Achievement.veteran => l.achVeteran,
    };

String achievementDescription(AppLocalizations l, Achievement a) => switch (a) {
      Achievement.firstNat20 => l.achFirstNat20Desc,
      Achievement.bookworm => l.achBookwormDesc,
      Achievement.guideDone => l.achGuideDoneDesc,
      Achievement.firstSession => l.achFirstSessionDesc,
      Achievement.heroBorn => l.achHeroBornDesc,
      Achievement.closeCall => l.achCloseCallDesc,
      Achievement.veteran => l.achVeteranDesc,
    };

const Map<Achievement, IconData> _icons = {
  Achievement.bookworm: Icons.menu_book_outlined,
  Achievement.guideDone: Icons.explore_outlined,
  Achievement.firstSession: Icons.tv_outlined,
  Achievement.heroBorn: Icons.person_outline,
  Achievement.closeCall: Icons.favorite_border,
  Achievement.veteran: Icons.event_repeat_outlined,
};

/// Simbolo del traguardo nel cerchio (icona, o "20" per il primo 20 naturale).
class AchievementGlyph extends StatelessWidget {
  const AchievementGlyph({super.key, required this.achievement, required this.color});
  final Achievement achievement;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final icon = _icons[achievement];
    if (icon != null) return Icon(icon, color: color, size: 26);
    return Text('20',
        style: Theme.of(context).textTheme.titleMedium?.copyWith(color: color, fontWeight: FontWeight.w700));
  }
}
