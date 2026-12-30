// COMPENDIO — scheda di un luogo toccato sulla mappa del Multiverso (29/12/2026, Parte 5):
// icona (della voce PNI; la voce generale usa CAT005), nome completo, per i piani esterni
// allineamento e città portale, per una città portale il piano a cui conduce; "Apri la voce"
// solo se la voce è tra quelle che chi guarda può vedere. Tutti i nomi vengono dai dati privati.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/cards/atlas_card.dart';
import '../../../core/widgets/feedback/atlas_new_badge.dart';
import '../../../core/widgets/icons/item_icon.dart';
import '../../domain/compendium_entry.dart';
import '../../providers/compendium_providers.dart';
import '../browse/entry_viewer.dart';
import 'multiverse_map.dart';

/// Icona della voce generale (unica a usare l'icona della categoria).
const String planeOverviewIcon = 'CAT005';

class PlaneCard extends ConsumerWidget {
  const PlaneCard({super.key, required this.data, required this.zoneKey});

  final MultiverseMapData data;
  final String zoneKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final t = data.text(zoneKey) ?? const {};
    final code = data.code(zoneKey);
    final visible = ref.watch(visibleCompendiumProvider).value ?? const [];
    final index = visible.indexWhere((e) => e.id == code);
    final muted = AtlasText.body.copyWith(color: context.atlas.textMuted);
    final align = t['allineamento_$lang'] ?? t['allineamento_it'];
    final town = t['citta'] as String?;
    final leadsTo = t['codice'] == null ? t['conduce_a'] as String? : null;
    String? nameOfCode(String c) => data.texts.entries
        .where((x) => (x.value as Map)['codice'] == c)
        .map((x) => data.name('${x.key}', lang, full: true))
        .firstOrNull;
    return AtlasCard(
      key: Key('plane-card-$zoneKey'),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ItemIcon(itemId: code ?? planeOverviewIcon, size: 48),
        const SizedBox(width: AtlasSpacing.md),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(data.name(zoneKey, lang, full: true),
                style: AtlasText.sectionTitle.copyWith(color: context.atlas.textPrimary)),
            if (align != null) Text(l10n.planeAlignment('$align'), style: muted),
            if (town != null) Text(l10n.planeGateTown(data.name(town, lang)), style: muted),
            if (leadsTo != null) Text(l10n.planeLeadsTo(nameOfCode(leadsTo) ?? leadsTo), style: muted),
            // Fuori dall'SRD (30/12/2026): se la voce del luogo viene dal pacchetto privato.
            if (index >= 0 && visible[index].source == EntrySource.privato) const AtlasNewBadge.outsideSrd(),
            if (index >= 0)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  key: Key('plane-open-$code'),
                  onPressed: () => openEntryViewer(context, [visible[index]], 0),
                  child: Text(l10n.planeOpenEntry),
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}
