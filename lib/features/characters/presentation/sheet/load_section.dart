// PERSONAGGI — sezione "Carico" della scheda (F5.4, 22/12/2026).
// Barra del peso portato (inventario + monete se l'interruttore è acceso) rispetto alla
// capacità di trasporto (REG031: Forza × 15 libbre, per la taglia). Oltre il limite la
// barra diventa color avviso e compare il testo della regola: SOLO un avviso, niente
// blocchi (il DM ha l'ultima parola). Pesi in kg o lb secondo le Impostazioni.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../rules/rules.dart';
import '../../../settings/provider/regional_provider.dart';
import '../../domain/character.dart';
import '../../domain/character_scores.dart';
import '../../domain/inventory_weight.dart';
import '../../providers/character_providers.dart';
import '../character_labels.dart';
import 'sheet_section.dart';

/// Altezza della barra (se troppo sottile: cambiare qui).
const double _barHeight = 12;

/// Velocità massima oltre il carico, in piedi (REG031: 5 ft = 1,5 m).
const double _overloadSpeedFt = 5;

class LoadSection extends ConsumerWidget {
  const LoadSection({super.key, required this.character});

  final Character character;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final f = ref.watch(atlasFormatsProvider);
    final lookup = ref.watch(catalogLookupProvider);
    final base = character.base;
    final strength = finalStrength(base); // con gli aumenti della creazione
    final load = totalLoadLb(character, lookup);
    final capacity = carryCapacityLb(strength, size: base.size);
    final drag = f.weight(dragLiftPushLb(strength, size: base.size));
    final over = checkLoad(load, strength: strength, size: base.size) != null;
    final color = over ? p.warning : p.primary;
    return SheetSection(
      icon: AtlasIcon(AtlasIcons.setWeight, color: p.primary),
      title: l10n.characterLoad,
      children: [
        Text(l10n.characterLoadValue(f.weight(load), f.weight(capacity)),
            key: const Key('load-value'), style: AtlasText.optionTitle.copyWith(color: p.textPrimary)),
        const SizedBox(height: AtlasSpacing.xs),
        Semantics(
          label: l10n.characterLoadValue(f.weight(load), f.weight(capacity)),
          excludeSemantics: true,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AtlasRadius.sm),
            child: LinearProgressIndicator(
              key: const Key('load-bar'),
              minHeight: _barHeight,
              value: capacity <= 0 ? 1 : (load / capacity).clamp(0, 1).toDouble(),
              color: color,
              backgroundColor: p.border,
            ),
          ),
        ),
        const SizedBox(height: AtlasSpacing.sm),
        if (over)
          Row(key: const Key('load-over'), crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.warning_amber_rounded, color: p.warning),
            const SizedBox(width: AtlasSpacing.sm),
            Expanded(
              child: Text(l10n.characterLoadOver(drag, f.length(_overloadSpeedFt)),
                  style: AtlasText.body.copyWith(color: p.textPrimary)),
            ),
          ]),
        Text(
          l10n.characterLoadHelp(f.weight(capacity), strength, sizeLabel(l10n, base.size), drag),
          style: AtlasText.subtitle.copyWith(color: p.textMuted),
        ),
        if (!character.play.countCoinWeight)
          Text(l10n.characterLoadNoCoins, style: AtlasText.subtitle.copyWith(color: p.textMuted)),
      ],
    );
  }
}
