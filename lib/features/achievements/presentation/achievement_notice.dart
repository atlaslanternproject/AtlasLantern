// Q11-6 (09/12/2026) — AVVISO di un traguardo: Lucien "compiaciuto" scende dall'alto
// con il nome del traguardo, resta ~4 secondi e risale (modello Traguardi.dc.html).
// Uno alla volta (coda achievementNoticeProvider); un tocco lo chiude subito.
// Con "Riduci animazioni" compare e scompare senza scendere.
// Sta sopra tutte le pagine (app.dart); non blocca i tocchi fuori dal riquadro.
// Tempi: _total e _slide qui sotto.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/mascot/atlas_mascot.dart';
import '../../../core/widgets/mascot/lucien_mood.dart';
import '../domain/achievement.dart';
import '../provider/achievements_provider.dart';
import 'achievement_texts.dart';

const Duration _total = Duration(milliseconds: 4500);
const double _slide = .12; // parte del tempo per scendere (e per risalire alla fine)

class AchievementNoticeHost extends ConsumerWidget {
  const AchievementNoticeHost({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(achievementNoticeProvider);
    return Stack(children: [
      child,
      if (queue.isNotEmpty)
        Positioned(
          left: AtlasSpacing.sm2,
          right: AtlasSpacing.sm2,
          top: 0,
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: _Notice(
                  key: ValueKey('${queue.first.key}-${queue.length}'),
                  achievement: queue.first,
                  onDone: ref.read(achievementNoticeProvider.notifier).pop,
                ),
              ),
            ),
          ),
        ),
    ]);
  }
}

class _Notice extends StatefulWidget {
  const _Notice({super.key, required this.achievement, required this.onDone});
  final Achievement achievement;
  final VoidCallback onDone;

  @override
  State<_Notice> createState() => _NoticeState();
}

class _NoticeState extends State<_Notice> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: _total,
    // "preserve": con "Riduci animazioni" del dispositivo Flutter accorcerebbe il tempo
    // di 20 volte e l'avviso sparirebbe subito (trovato il 09/12/2026).
    animationBehavior: AnimationBehavior.preserve,
  )
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDone();
    })
    ..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// 0 = fuori dallo schermo, 1 = al suo posto.
  double _shown(double t) {
    if (MediaQuery.disableAnimationsOf(context)) return 1;
    if (t < _slide) return Curves.easeOutCubic.transform(t / _slide);
    if (t > 1 - _slide) return 1 - Curves.easeInCubic.transform((t - 1 + _slide) / _slide);
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.atlas, l = context.l10n;
    final name = achievementName(l, widget.achievement);
    final card = Semantics(
      liveRegion: true,
      label: '${l.achievementNoticeLabel}: $name',
      excludeSemantics: true,
      child: Material(
        key: const Key('achievement-notice'),
        color: p.raisedSurface,
        elevation: 8,
        shadowColor: p.shadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AtlasRadius.md),
          side: BorderSide(color: p.gold),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AtlasRadius.md),
          onTap: widget.onDone,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AtlasSpacing.sm, AtlasSpacing.xs, AtlasSpacing.md, AtlasSpacing.xs),
            child: Row(children: [
              const AtlasMascot(mood: LucienMood.compiaciuto, size: 64),
              const SizedBox(width: AtlasSpacing.sm),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(l.achievementNoticeLabel.toUpperCase(),
                      style: AtlasText.subtitle.copyWith(color: p.gold, fontWeight: FontWeight.w700, letterSpacing: 1)),
                  Text(name, style: AtlasText.optionTitle.copyWith(color: p.textPrimary)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
    return AnimatedBuilder(
      animation: _c,
      child: card,
      builder: (context, child) {
        final v = _shown(_c.value);
        return FractionalTranslation(translation: Offset(0, (v - 1) * 1.4), child: child);
      },
    );
  }
}
