// TAVERNA — la riga di un personaggio (disegno "taverna", 31/12/2026): ritratto tondo (o il simbolo
// della classe), nome, specie e classi, punti ferita. Con lo stato di gioco acceso mostra gli
// attuali ("13/31") e la barra colorata; altrimenti solo i massimi, senza fingere una barra piena.
// Un personaggio nato con il modulo breve non ha classe: restano Forza e taglia.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../rules/rules.dart';
import '../../../../compendium/presentation/entry_icon.dart';
import '../../domain/character.dart';
import '../../domain/state/sheet_state.dart';
import '../../providers/game_state_provider.dart';
import '../../providers/portrait_providers.dart';
import '../../providers/sheet_providers.dart';
import '../character_labels.dart';
import '../portrait/ornate_portrait.dart';

/// Ritratto e altezza della barra dei punti ferita (se troppo grandi: cambiare qui).
const double _portraitSize = 64;
const double _barHeight = 8;

class TavernRow extends ConsumerWidget {
  const TavernRow({super.key, required this.character, required this.onTap});

  final Character character;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.atlas;
    final catalog = ref.watch(sheetCatalogProvider);
    final who = characterWho(context, catalog, character.base);
    final cls = catalog.byId[character.base.build.classes.firstOrNull?.id];
    final hp = sheetState(character, catalog).hp;
    final live = ref.watch(gameStateProvider);
    final portrait = ref.watch(characterPortraitProvider(character.id));
    final symbol = Container(
      width: _portraitSize,
      height: _portraitSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: p.background, border: Border.all(color: p.primary, width: 2)),
      child: cls == null ? AtlasIcon(AtlasIcons.navCharacters, color: p.primary) : EntryIcon(entry: cls, size: _portraitSize * .6),
    );
    return Material(
      color: p.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.md), side: BorderSide(color: p.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AtlasSpacing.sm2),
          child: Row(children: [
            portrait == null ? symbol : RoundPortrait(image: portrait, size: _portraitSize, fallback: symbol),
            const SizedBox(width: AtlasSpacing.sm2),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(character.base.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: AtlasText.sectionTitle.withTitleFont(context).copyWith(color: p.textPrimary, height: 1.2)),
                Text(who.isEmpty ? characterSummaryText(context.l10n, character.base) : who, style: AtlasText.subtitle.copyWith(color: p.textSecondary, height: 1.2)),
                if (live && hp != null) ...[const SizedBox(height: AtlasSpacing.sm), _bar(p, hp)],
              ]),
            ),
            if (hp != null) ...[
              const SizedBox(width: AtlasSpacing.sm),
              Column(mainAxisSize: MainAxisSize.min, children: [
                Text(live ? '${hp.current}/${hp.max}' : '${hp.max}', style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold, height: 1.2)),
                Text(context.l10n.creationNumber('hp'), style: AtlasText.subtitle.copyWith(color: p.textSecondary, height: 1.2)),
              ]),
            ],
          ]),
        ),
      ),
    );
  }

  // Verde sopra la metà, giallo fino alla metà (Sanguinante, REG), rosso a zero.
  Widget _bar(AtlasPalette p, HitPoints hp) => ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AtlasRadius.sm),
          child: LinearProgressIndicator(
            minHeight: _barHeight,
            value: hp.current / hp.max,
            color: hp.isZero ? p.error : (hp.current * 2 <= hp.max ? p.warning : p.success),
            backgroundColor: p.background,
          ),
        ),
      );
}
