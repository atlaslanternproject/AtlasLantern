// CREAZIONE — "Personaggi pronti" (disegno "pronti", 30/12/2026): dodici eroi di 1° livello, uno
// per classe, con i filtri Tutti, Facili, Combattono, Lanciano magie. Toccandone uno si apre la sua
// pagina. I dati sono in assets/creation/ready.json (creation_ready.dart).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/app_routes.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../data/creation_ready_provider.dart';
import '../../data/creation_view_provider.dart';
import '../../domain/creation_ready.dart';
import '../creation_chips.dart';
import '../creation_names.dart';
import '../creation_notice.dart';
import '../creation_ornate_frame.dart';
import '../creation_shell.dart';

/// Larghezza minima di un riquadro (tre sul telefono, quattro sul computer).
const double _tileMin = 104;
const double _tileWide = 230;

class ReadyListPage extends ConsumerStatefulWidget {
  const ReadyListPage({super.key});

  @override
  ConsumerState<ReadyListPage> createState() => _ReadyListPageState();
}

class _ReadyListPageState extends ConsumerState<ReadyListPage> {
  String _filter = 'all';

  bool _shown(ReadyCharacter c) => switch (_filter) {
        'easy' => c.difficulty == ReadyDifficulty.easy,
        'fight' => c.kind == ReadyKind.fight,
        'magic' => c.kind == ReadyKind.magic,
        _ => true,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ready = ref.watch(readyCharactersProvider);
    return CreationShell(
      title: l10n.creationMethodReady,
      subtitle: l10n.creationReadySubtitle,
      builder: (context) {
        if (ready.hasError) return [AtlasErrorBox(message: l10n.creationReadyError)];
        final list = [for (final c in ready.value ?? const <ReadyCharacter>[]) if (_shown(c)) c];
        return [
          CreationChips(
            keyPrefix: 'ready-filter',
            options: [for (final f in const ['all', 'easy', 'fight', 'magic']) CreationOption(f, l10n.creationReadyFilter(f))],
            selected: [_filter],
            onChanged: (l) => setState(() => _filter = l.firstOrNull ?? 'all'),
          ),
          const SizedBox(height: AtlasSpacing.md),
          LayoutBuilder(builder: (context, c) {
            const gap = AtlasSpacing.sm;
            final wide = c.maxWidth >= _tileWide * 3;
            final min = wide ? _tileWide : _tileMin * MediaQuery.textScalerOf(context).scale(1);
            final columns = ((c.maxWidth + gap) / (min + gap)).floor().clamp(1, wide ? 4 : 3);
            return Column(children: [
              for (var i = 0; i < list.length; i += columns)
                Padding(
                  padding: const EdgeInsets.only(bottom: gap),
                  child: IntrinsicHeight(
                    child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      for (var k = i; k < i + columns; k++) ...[
                        if (k > i) const SizedBox(width: gap),
                        Expanded(child: k < list.length ? _tile(context, list[k], wide: wide) : const SizedBox()),
                      ],
                    ]),
                  ),
                ),
            ]);
          }),
          const SizedBox(height: AtlasSpacing.sm),
          CreationNotice(title: l10n.creationReadyCopyTitle, body: l10n.creationReadyCopyBody, info: true, icon: Icons.shield_outlined),
        ];
      },
    );
  }

  Widget _tile(BuildContext context, ReadyCharacter c, {required bool wide}) {
    final l10n = context.l10n;
    final p = context.atlas;
    final names = CreationNames.of(context, ref.watch(creationCatalogProvider));
    final cls = names.entry(c.id), species = names.entry(c.draft.speciesId!), level = l10n.creationReadyDifficulty(c.difficulty.name);
    final color = switch (c.difficulty) { ReadyDifficulty.easy => p.success, ReadyDifficulty.medium => p.gold, ReadyDifficulty.hard => p.error };
    return Semantics(
      button: true,
      label: [cls, species, l10n.creationReadyLine(c.id), l10n.creationReadyDifficultyLabel(level)].join(', '),
      excludeSemantics: true,
      child: Material(
        color: p.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.md), side: BorderSide(color: p.border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('ready-${c.id}'),
          onTap: () => context.push(AppRoutes.creationReadyOne(c.id)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AtlasSpacing.sm2, horizontal: AtlasSpacing.xs),
              child: Column(children: [
                CreationOrnateFrame(cls: names.catalog.byId[c.id], width: wide ? 100 : 56),
                const SizedBox(height: AtlasSpacing.sm),
                FittedBox(fit: BoxFit.scaleDown, child: Text(cls, style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold).withTitleFont(context))),
                Text(species, textAlign: TextAlign.center, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
                if (wide) Text(l10n.creationReadyLine(c.id), textAlign: TextAlign.center, style: AtlasText.subtitle.copyWith(color: p.textPrimary)),
                const Spacer(),
                const SizedBox(height: AtlasSpacing.xs),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.sm2, vertical: AtlasSpacing.xs),
                  decoration: BoxDecoration(border: Border.all(color: color), borderRadius: BorderRadius.circular(AtlasRadius.lg)),
                  child: Text(level, style: AtlasText.subtitle.copyWith(color: color, fontWeight: FontWeight.w600)),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
