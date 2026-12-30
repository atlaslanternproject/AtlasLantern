// SCHEDA — linguetta PRIVILEGI (disegno "scheda-privilegi", 30/12/2026): un riquadro per classe,
// uno per sottoclasse e uno per specie e talenti, con le scelte fatte e le righe chiuse (feature_row.dart). I testi
// sono quelli della Biblioteca, ritagliati (class_text.dart, trait_text.dart), mai riscritti.
// "Usa" e gli usi rimasti dei disegni arriveranno con lo stato di gioco. Cosa manca (classe, specie,
// sottoclasse, voce non visibile) si dice con una frase. Elenchi: domain/sheet/sheet_features.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../compendium/domain/class_text.dart';
import '../../../../../compendium/domain/compendium_entry.dart';
import '../../../../../compendium/domain/trait_text.dart';
import '../../../../../compendium/presentation/species_facts.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/widgets/brand/atlas_loader.dart';
import '../../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../../rules/rules.dart';
import '../../../../creation/domain/creation_catalog.dart';
import '../../../../creation/presentation/creation_names.dart';
import '../../../domain/character.dart';
import '../../../domain/character_scores.dart' show abilityMaxKey;
import '../../../domain/sheet/sheet_features.dart';
import '../../../providers/sheet_providers.dart';
import '../sheet_card.dart';
import '../sheet_frame.dart';
import 'feature_row.dart';

class FeaturesTab extends ConsumerWidget {
  const FeaturesTab({super.key, required this.character});

  final Character character;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(sheetReadyProvider)) return const Center(child: AtlasLoader());
    final l10n = context.l10n;
    final catalog = ref.watch(sheetCatalogProvider);
    final names = CreationNames.of(context, catalog);
    final b = character.base.build;
    final gone = [
      for (final c in b.classes) ...[
        if (catalog.entry(c.id, 'class') == null) c.id,
        if (c.subclass case final s? when catalog.byId[s] == null) s,
      ],
      if (b.species case final s? when catalog.entry(s.id, 'species') == null) s.id,
      for (final f in b.feats) if (catalog.entry(f.id, 'feat') == null) f.id,
    ];
    final notes = [
      if (b.classes.isEmpty || b.species == null) AtlasErrorBox(key: const Key('features-incomplete'), message: l10n.sheetFeaturesIncomplete, info: true),
      if (gone.isNotEmpty) AtlasErrorBox(key: const Key('features-gone'), message: l10n.sheetFeaturesGone(gone.toSet().join(', ')), info: true),
    ];
    final classes = [for (final g in sheetFeatureGroups(character.base, catalog)) ?_group(context, names, g)];
    final rows = [..._species(context, names, catalog), ..._feats(context, names, catalog)];
    final origin = [if (rows.isNotEmpty) _titled(context, l10n.sheetSpeciesAndFeats, rows)];
    if (!SheetFrame.isWide(context) || origin.isEmpty || classes.isEmpty) return _column([...notes, ...classes, ...origin], gap: AtlasSpacing.sm);
    return _column([
      ...notes,
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: _column(classes, gap: AtlasSpacing.md)),
        const SizedBox(width: AtlasSpacing.md),
        Expanded(child: _column(origin, gap: AtlasSpacing.md)),
      ]),
    ], gap: AtlasSpacing.md);
  }

  Widget _column(List<Widget> children, {double gap = AtlasSpacing.sm}) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final (i, w) in children.indexed) ...[if (i > 0) SizedBox(height: gap), w],
      ]);

  Widget _titled(BuildContext context, String title, List<Widget> rows) => SheetCard(
        title: title,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final (i, w) in rows.indexed) ...[if (i > 0) Divider(height: 1, color: context.atlas.border), w],
        ]),
      );

  String _text(CompendiumEntry e, String lang) => e.textIn(lang) ?? e.textIn('en') ?? '';
  String _local(Map<String, String> n, String lang) => n[lang] ?? n['it'] ?? n['en'] ?? '';

  Widget? _group(BuildContext context, CreationNames names, SheetFeatureGroup g) {
    final e = names.catalog.byId[g.entryId];
    if (e == null) return null;
    final l10n = context.l10n, lang = names.lang;
    final parts = splitClassText(_text(e, lang));
    Widget row(SheetFeature f) {
      final name = _local(f.feature.name, lang);
      final section = featureSection(parts, name, f.feature.level);
      final options = [for (final c in f.choices) for (final o in c.choice.options) if (c.picks.contains(o.code)) _local(o.name, lang)];
      final picked = [
        for (final c in f.choices)
          for (final code in c.picks) c.choice.options.where((o) => o.code == code).map((o) => _local(o.name, lang)).firstOrNull ?? names.entry(code),
      ];
      return FeatureRow(
        key: Key('feature-${g.entryId}-${f.feature.code}-${f.feature.level}'),
        entry: e,
        title: name,
        preview: picked.isEmpty ? l10n.sheetSpellLevel(f.feature.level) : picked.join(', '),
        chosen: picked.isEmpty ? null : l10n.sheetChosen(picked.join(', ')),
        text: section?.bodyOf(parts.text) ?? '',
        parts: [for (final s in parts.options) if (options.contains(s.title)) (s.title, s.bodyOf(parts.text))],
      );
    }

    return _titled(context, g.subclass ? e.displayName(lang) : l10n.creationClassLevel(e.displayName(lang), g.level), [
      for (final f in g.features) row(f),
      if (g.subclassMissing) AtlasErrorBox(key: const Key('features-no-subclass'), message: l10n.sheetNoSubclass, info: true),
    ]);
  }

  List<Widget> _species(BuildContext context, CreationNames names, CreationCatalog catalog) {
    final pick = character.base.build.species;
    final e = catalog.entry(pick?.id, 'species');
    final data = pick == null ? null : catalog.speciesData(pick.id);
    if (e == null || data == null) return const [];
    final option = data.option(pick!.option);
    String detail(SpeciesTrait t) => [
          if (t.code == data.choiceTrait && option != null) names.speciesOption(option),
          for (final l in t.spells.values) ...l.map(names.entry),
          if (t.code == data.choiceTrait && option != null) for (final l in option.spells.values) ...l.map(names.entry),
          if (t.raw['skills'] is List && pick.skill != null) names.entry(pick.skill!),
        ].join(', ');
    return [
      for (final t in sheetTraits(character.base, catalog))
        () {
          final name = speciesTraitLabel(context.l10n, t), more = detail(t);
          return FeatureRow(
            key: Key('trait-${t.code}'),
            entry: e,
            title: name,
            preview: more.isEmpty ? context.l10n.sheetTraitOf(e.displayName(names.lang)) : more,
            chosen: more.isEmpty ? null : more,
            text: traitText(_text(e, names.lang), name),
          );
        }(),
    ];
  }

  List<Widget> _feats(BuildContext context, CreationNames names, CreationCatalog catalog) {
    final l10n = context.l10n;
    String pick(String key, String code) => switch (key) {
          'spellList' => l10n.compClassName(code),
          'spellAbility' || 'abilities' => l10n.ruleAbilityName(code),
          _ => names.entry(code),
        };
    return [
      for (final (i, f) in character.base.build.feats.indexed)
        if (catalog.entry(f.id, 'feat') case final e?)
          () {
            final picks = [for (final MapEntry(:key, :value) in f.choices.entries) if (key != abilityMaxKey) for (final c in value) pick(key, c)].join(', ');
            return FeatureRow(
              key: Key('feat-$i-${f.id}'),
              entry: e,
              title: e.displayName(names.lang),
              preview: picks.isEmpty ? l10n.sheetFeatFrom(f.source.name) : picks,
              chosen: picks.isEmpty ? null : l10n.sheetChosen(picks),
              text: _text(e, names.lang),
            );
          }(),
    ];
  }
}
