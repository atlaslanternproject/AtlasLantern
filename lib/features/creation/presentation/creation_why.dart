// CREAZIONE — i quattro numeri del 1° livello (PF, CA, Iniziativa, Velocità) e, toccandoli, "Perché
// questo numero?" con la somma spiegata riga per riga (disegni "crea-riepilogo" e "perche",
// 30/12/2026). I calcoli sono in creation_numbers.dart; qui solo le parole. Le distanze seguono
// Torre > Lingua (metri o piedi).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../core/widgets/tables/atlas_table.dart';
import '../../../rules/rules.dart';
import '../../settings/provider/regional_provider.dart';
import '../domain/creation_numbers.dart';
import '../domain/creation_view.dart';
import 'creation_names.dart';
import 'creation_theme.dart';

/// I quattro numeri, nell'ordine dei disegni.
const List<String> creationNumberIds = ['hp', 'ac', 'initiative', 'speed'];

class CreationNumbersRow extends ConsumerWidget {
  const CreationNumbersRow({super.key, required this.view, this.only = creationNumberIds});

  /// Quali numeri mostrare (il disegno "casuale" ne ha tre, in fila).
  final List<String> only;

  final CreationView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final f = ref.watch(atlasFormatsProvider);
    final names = CreationNames.of(context, view.catalog);
    final n = creationNumbers(view);

    String feet(int v) => '${v < 0 ? '−' : ''}${f.length(v.abs().toDouble())}';
    String label(ExplainStep s) => switch (s.code) {
          'ability' => l10n.creationWhyAbility(l10n.ruleAbilityName(s.detail!), view.scores[s.detail!]!),
          'entry' => names.entry(s.detail!),
          'proficiency' => l10n.creationWhyProficiency(names.entry(s.detail!)),
          'heavyArmor' => l10n.creationWhyHeavyArmor(names.entry(s.detail!)),
          final code => l10n.creationWhyStep(code),
        };
    Widget box(String id, Explained<int>? value) {
      final speed = id == 'speed';
      String show(int v, {bool sign = false}) => speed ? feet(v) : (sign ? signed(v) : '$v');
      final shown = value == null ? '—' : show(value.value, sign: id == 'initiative');
      void why() => showAtlasPopup<void>(
            context,
            (c) => AtlasPopup(
              key: Key('creation-why-$id'),
              title: l10n.creationWhyTitle,
              content: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(l10n.creationWhyCase(l10n.creationNumberName(id), shown), textAlign: TextAlign.center, style: AtlasText.body.copyWith(color: p.textPrimary)),
                if (!speed && value!.steps.length > 1)
                  Text(formula(value), textAlign: TextAlign.center, style: AtlasText.optionTitle.copyWith(color: p.gold)),
                const SizedBox(height: AtlasSpacing.sm),
                AtlasTable(
                  header: [l10n.creationWhyFrom, l10n.creationWhyValue],
                  rows: [for (final (i, s) in value!.steps.indexed) [label(s), show(s.value, sign: !speed && (i > 0 || id == 'initiative'))]],
                ),
                const SizedBox(height: AtlasSpacing.sm),
                Text(l10n.creationWhyNote(id), style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
              ]),
              actions: [AtlasPopupButton(text: l10n.commonUnderstood, onPressed: () => Navigator.pop(c))],
            ),
          );
      return Semantics(
        button: value != null,
        label: '${l10n.creationNumberName(id)}: $shown',
        excludeSemantics: true,
        child: Material(
          color: creationSoft(p),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.md), side: BorderSide(color: p.border)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('creation-number-$id'),
            onTap: value == null ? null : why,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AtlasSpacing.sm, horizontal: AtlasSpacing.xs),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  FittedBox(child: Text(shown, style: AtlasText.sectionTitle.copyWith(color: p.textPrimary))),
                  FittedBox(child: Text(l10n.creationNumber(id), style: AtlasText.subtitle.copyWith(color: p.textSecondary))),
                ]),
              ),
            ),
          ),
        ),
      );
    }

    final values = {'hp': n.hp, 'ac': n.ac, 'initiative': n.initiative, 'speed': n.speed};
    final boxes = [for (final id in only) box(id, values[id])];
    return LayoutBuilder(builder: (context, c) {
      // Quattro in fila o due e due; tre stanno in fila anche in un posto più stretto.
      final need = AtlasLayout.crampedRowWidth * boxes.length / creationNumberIds.length - AtlasSpacing.md;
      final columns = c.maxWidth / MediaQuery.textScalerOf(context).scale(1) < need ? 2 : boxes.length;
      final width = (c.maxWidth - AtlasSpacing.sm * (columns - 1)) / columns;
      return Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.sm, children: [for (final b in boxes) SizedBox(width: width, child: b)]);
    });
  }
}
