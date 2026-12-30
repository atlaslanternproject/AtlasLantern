// CREAZIONE — pacchetti di classe o background (mockup "crea-borsa"): un riquadro grande per
// opzione (in oro quello scelto), l'elenco del contenuto con le spunte e le voci da scegliere.
// Ogni voce ha la sua icona della Biblioteca; sul computer il contenuto sta nella colonna a destra.
// Sul telefono il contenuto è una riga chiusa e ogni voce da scegliere la sua tendina.
// Usato due volte dal passo 6 (steps/equipment_step.dart).
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../rules/rules.dart';
import '../../../core/widgets/cards/atlas_fold_row.dart';
import 'creation_equipment_list.dart';
import 'creation_fold.dart';
import 'creation_gold.dart';
import 'creation_layout.dart';
import 'creation_names.dart';
import 'creation_widgets.dart';
import 'creation_theme.dart';

/// Un'opzione: codice (a, b, c), monete d'oro e contenuto già in parole.
class EquipmentPack {
  const EquipmentPack({required this.code, required this.gp, required this.lines});
  final String code;
  final int gp;
  final List<EquipmentText> lines;
}

/// Una voce da scegliere: posto, codici possibili, scelta fatta ('' = nessuna).
class EquipmentPick {
  const EquipmentPick(this.index, this.from, this.value, {this.fixed = false});
  final int index;
  final List<String> from;
  final String value;

  /// Già deciso altrove (strumento del Monaco): non si chiede.
  final bool fixed;
}

/// Contenuto di un pacchetto in parole (quantità, nome, "uno a scelta"). [tool] = strumento già
/// scelto per le voci "come lo strumento".
List<EquipmentText> equipmentLines(Map? option, CreationNames names, String? tool) {
  final l10n = names.l10n;
  EquipmentText line(Map it) {
    final count = (it['count'] as num? ?? 1).toInt();
    final choose = it['choose'];
    final String label;
    // Voce a scelta: l'icona della prima possibile.
    final id = it['sameAsTool'] == true ? tool : (it['id'] ?? (choose is List ? choose.firstOrNull : null)) as String?;
    if (it['sameAsTool'] == true) {
      label = tool != null ? names.entry(tool) : l10n.creationEquipmentSameTool;
    } else if (choose is List && choose.every((c) => names.catalog.byId.containsKey(c))) {
      label = choose.map((c) => names.entry('$c')).join(l10n.compSpeciesOr);
    } else if (choose != null) {
      label = l10n.creationEquipmentPickOne;
    } else if (it['name'] case final Map n) {
      label = '${n[names.lang] ?? n['en'] ?? ''}';
    } else {
      label = names.entry('${it['id']}');
    }
    return (text: count > 1 ? l10n.compPackItem(count, label) : label, id: names.catalog.byId.containsKey(id) ? id : null);
  }

  return [for (final it in ((option?['items'] as List?) ?? const []).whereType<Map>()) line(it)];
}

class CreationEquipmentGroup extends StatelessWidget {
  const CreationEquipmentGroup({
    super.key,
    required this.names,
    required this.keyPrefix,
    required this.title,
    required this.options,
    required this.selected,
    required this.picks,
    required this.onOption,
    required this.onPick,
  });

  final CreationNames names;
  final String keyPrefix;
  final String title;
  final List<EquipmentPack> options;
  final String? selected;
  final List<EquipmentPick> picks;
  final ValueChanged<String> onOption;
  final void Function(int index, String id) onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final packs = options.where((o) => o.lines.isNotEmpty).length;
    final chosen = options.where((o) => o.code == selected).firstOrNull;
    String name(EquipmentPack o) => o.lines.isEmpty ? l10n.creationEquipmentGold : (packs > 1 ? l10n.creationEquipmentPackN(o.code.toUpperCase()) : l10n.creationEquipmentPack);
    // Icona del riquadro: la dotazione del pacchetto, altrimenti la sua prima voce.
    String? packIcon(EquipmentPack o) =>
        (o.lines.where((l) => names.catalog.byId[l.id]?.data['category'] == 'pack').firstOrNull ?? o.lines.firstOrNull)?.id;
    final main = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      CreationSectionTitle(title),
      LayoutBuilder(builder: (context, c) {
        final cramped = AtlasLayout.isCramped(c.maxWidth, MediaQuery.textScalerOf(context).scale(1));
        final tiles = [
          for (final o in options)
            _PackTile(
              key: Key('$keyPrefix-${o.code}'),
              title: name(o),
              subtitle: o.lines.isEmpty
                  ? l10n.creationEquipmentGp(o.gp)
                  : [l10n.creationEquipmentItems(o.lines.length), if (o.gp > 0) l10n.creationEquipmentGp(o.gp)].join(' + '),
              icon: equipmentIcon(names, o.lines.isEmpty ? Coin.gp.code : packIcon(o), 40),
              selected: o.code == selected,
              onTap: () => onOption(o.code),
            ),
        ];
        if (cramped) {
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final t in tiles) Padding(padding: const EdgeInsets.only(bottom: AtlasSpacing.sm), child: t),
          ]);
        }
        return IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final (i, t) in tiles.indexed) ...[if (i > 0) const SizedBox(width: AtlasSpacing.sm), Expanded(child: t)],
          ]),
        );
      }),
    ]);
    Widget pickChips(EquipmentPick x) => CreationChips(
          keyPrefix: '$keyPrefix-pick-${x.index}',
          options: [for (final id in x.from) CreationOption(id, names.entry(id))],
          selected: [if (x.value.isNotEmpty) x.value],
          onChanged: (l) => onPick(x.index, l.firstOrNull ?? ''),
        );
    final phone = AtlasLayout.isPhone(context);
    final content = chosen == null ? null : CreationEquipmentList(names: names, lines: chosen.lines, gp: chosen.gp, checks: true);
    final side = chosen == null
        ? null
        : phone
            ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: AtlasSpacing.sm, children: [
                for (final x in picks)
                  if (!x.fixed)
                    CreationFold(
                      key: ValueKey('$keyPrefix-${chosen.code}-${x.index}'),
                      id: '$keyPrefix-${x.index}',
                      title: l10n.creationEquipmentChoose,
                      preview: x.value.isEmpty ? l10n.creationToFinish : names.entry(x.value),
                      done: x.value.isNotEmpty,
                      child: pickChips(x),
                    ),
                AtlasFoldRow(
                  key: Key('$keyPrefix-content'),
                  title: l10n.creationEquipmentContent,
                  preview: [for (final l in chosen.lines) l.text, if (chosen.gp > 0) l10n.creationEquipmentGp(chosen.gp)].join(', '),
                  child: content!,
                ),
              ])
            : CreationCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(l10n.creationEquipmentContent, style: AtlasText.optionTitle.copyWith(color: p.textPrimary).withTitleFont(context)),
                  content!,
                  for (final x in picks)
                    if (!x.fixed) ...[
                      CreationSectionTitle(l10n.creationEquipmentChoose, count: x.value.isEmpty ? 0 : 1, of: 1),
                      pickChips(x),
                    ],
                ]),
              );
    return Padding(padding: EdgeInsets.only(bottom: phone ? AtlasSpacing.sm : AtlasSpacing.md), child: CreationTwoPanes(main: main, side: side));
  }
}

class _PackTile extends StatelessWidget {
  const _PackTile({super.key, required this.title, required this.subtitle, required this.icon, required this.selected, required this.onTap});

  final String title;
  final String subtitle;
  final Widget icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    return Semantics(
      button: true,
      selected: selected,
      label: '$title, $subtitle',
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AtlasRadius.md),
          child: Ink(
            padding: EdgeInsets.symmetric(horizontal: AtlasSpacing.sm, vertical: AtlasLayout.isPhone(context) ? AtlasSpacing.sm : AtlasSpacing.md),
            decoration: creationBox(p, selected: selected),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              icon,
              const SizedBox(height: AtlasSpacing.sm),
              Text(title, textAlign: TextAlign.center, style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold, height: 1.2)),
              Text(subtitle, textAlign: TextAlign.center, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
            ]),
          ),
        ),
      ),
    );
  }
}
