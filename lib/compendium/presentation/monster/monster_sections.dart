// COMPENDIO — parti di testo della scheda di un MOSTRO (29/12/2026, Parte 4): Tratti, Azioni,
// Azioni bonus, Reazioni ("**Nome.** testo", con il pulsante Tira accanto alle azioni che hanno
// un attacco o dei dadi di danno: monster_roll.dart) e "Usi nel gioco" (Forma selvatica, Trova
// famiglio, Metamorfosi, Patto della catena, Animare morti), con la voce collegata da aprire se
// chi guarda la può vedere. Colori, spazi e caratteri dai token del tema; pulsanti di 48 px.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/cards/atlas_card.dart';
import '../../domain/compendium_entry.dart';
import '../../domain/monster.dart';
import '../../domain/monster_attack.dart';
import '../../providers/compendium_providers.dart';
import '../browse/entry_viewer.dart';
import '../entry_text.dart';
import 'monster_roll.dart';

class MonsterSections extends ConsumerWidget {
  const MonsterSections({super.key, required this.entry});

  final CompendiumEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final title = AtlasText.sectionTitle.copyWith(color: context.atlas.textPrimary);
    Widget section(String key, String label, {bool rolls = false}) {
      final items = monsterList(entry, key, lang);
      if (items.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: AtlasSpacing.md),
        child: AtlasCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(label, style: title),
            for (final (i, (name, text)) in items.indexed) ...[
              const SizedBox(height: AtlasSpacing.sm),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: EntryText('**$name.** $text')),
                if (rolls)
                  if (parseMonsterAttack(text) case final a?) ...[
                    const SizedBox(width: AtlasSpacing.sm),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget, minWidth: AtlasLayout.minTouchTarget),
                      child: FilledButton(
                        key: Key('monster-roll-$key-$i'),
                        onPressed: () => rollMonsterAction(context, ref, name, a),
                        child: Semantics(label: l10n.monsterRollLabel(name), child: Text(l10n.monsterRoll)),
                      ),
                    ),
                  ],
              ]),
            ],
          ]),
        ),
      );
    }

    final visible = ref.watch(visibleCompendiumProvider).value ?? const <CompendiumEntry>[];
    final byId = {for (final v in visible) v.id: v};
    final uses = (entry.data['usi'] as Map?) ?? const {};
    final ws = wildShapeMinLevel(entry);
    final useRows = <(String, String?)>[
      if (ws != null) (l10n.monsterWildShape(ws), 'CLS004'),
      if (uses['trovaFamiglio'] == true) (l10n.monsterFamiliar, 'SPL062'),
      if (uses['metamorfosi'] == true) (l10n.monsterPolymorph, 'SPL201'),
      if (uses['pattoDellaCatena'] == true) (l10n.monsterChain, 'CLS012'),
      if (uses['animareMorti'] == true) (l10n.monsterAnimate, 'SPL128'),
      // Creature richiamate da una voce (29/12/2026): la voce che la usa, se chi guarda la vede.
      for (final id in switch (entry.data['richiamataDa']) { final String s => [s], final List l => [...l.map((x) => '$x')], _ => <String>[] })
        (l10n.monsterCalledBy, id),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      section('tratti', l10n.monsterTraits),
      section('azioni', l10n.monsterActions, rolls: true),
      section('azioni_bonus', l10n.monsterBonusActions, rolls: true),
      section('reazioni', l10n.monsterReactions, rolls: true),
      if (useRows.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: AtlasSpacing.md),
          child: AtlasCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(l10n.monsterUses, style: title),
              for (final (label, id) in useRows)
                if (byId[id] case final target?)
                  TextButton(
                    key: Key('monster-use-$id'),
                    style: TextButton.styleFrom(alignment: Alignment.centerLeft, minimumSize: const Size(0, AtlasLayout.minTouchTarget)),
                    onPressed: () => openEntryViewer(context, [target], 0),
                    child: Text('$label · ${target.displayName(lang)}'),
                  )
                else
                  Text(label, style: AtlasText.body.copyWith(color: context.atlas.textPrimary)),
            ]),
          ),
        ),
    ]);
  }
}
