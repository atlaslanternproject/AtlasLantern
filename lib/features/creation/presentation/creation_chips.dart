// CREAZIONE — scelte brevi (abilità, taglia, armi, lingue…), UNICHE per tutti i passi (disegni
// 04_taverna: riquadri azzurri con la spunta). Il testo va a capo invece di tagliarsi (telefono
// da 320 px con testo al 200%); [CreationOption.note] è la riga piccola sotto il nome: da dove
// arriva già ("dal background") o un dato (la maestria di un'arma).
// Una voce spenta si vede ma non si tocca; una già scelta si può sempre togliere, tranne quelle
// fisse ([CreationOption.fixed]: il Comune, che hanno tutti).
import 'package:flutter/material.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_selection.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';

class CreationOption {
  const CreationOption(this.code, this.label, {this.note, this.enabled = true, this.fixed = false});

  final String code;
  final String label;
  final String? note;
  final bool enabled;

  /// Sempre segnata, non si toglie e non conta fra le scelte.
  final bool fixed;
}

class CreationChips extends StatelessWidget {
  const CreationChips({super.key, required this.options, required this.selected, required this.onChanged, this.max = 1, this.keyPrefix = 'chip', this.columns});

  final List<CreationOption> options;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;

  /// Quante se ne possono scegliere (1 = la nuova prende il posto della vecchia).
  final int max;
  final String keyPrefix;

  /// Riquadri tutti larghi uguali su [columns] colonne (es. le lingue); null = larghi quanto il testo.
  final int? columns;

  void _tap(String code) {
    if (selected.contains(code)) return onChanged([for (final s in selected) if (s != code) s]);
    if (max == 1) return onChanged([code]);
    if (selected.length < max) onChanged([...selected, code]);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final cramped = AtlasLayout.isCramped(c.maxWidth, MediaQuery.textScalerOf(context).scale(1));
        final n = cramped ? 1 : columns;
        final width = n == null ? null : (c.maxWidth - AtlasSpacing.sm * (n - 1)) / n;
        return Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.sm, children: [
          for (final o in options)
            SizedBox(
              width: width,
              child: _Chip(
                key: Key('$keyPrefix-${o.code}'),
                option: o,
                selected: o.fixed || selected.contains(o.code),
                onTap: !o.fixed && (o.enabled || selected.contains(o.code)) ? () => _tap(o.code) : null,
              ),
            ),
        ]);
      });
}

class _Chip extends StatelessWidget {
  const _Chip({super.key, required this.option, required this.selected, required this.onTap});

  final CreationOption option;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final sel = p.selection;
    final radius = BorderRadius.circular(AtlasRadius.md);
    final off = onTap == null && !selected;
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: [option.label, ?option.note].join(', '),
      excludeSemantics: true,
      child: Material(
        color: selected ? Color.alphaBlend(sel.fill(p), p.surface) : p.surface,
        shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: selected ? p.primary : p.border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget, minWidth: AtlasLayout.minTouchTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.sm2, vertical: AtlasSpacing.xs),
              child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                if (selected) ...[Icon(Icons.check, size: 18, color: sel.icon), const SizedBox(width: AtlasSpacing.sm)],
                Flexible(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(
                      option.label,
                      textAlign: TextAlign.center,
                      style: AtlasText.body.copyWith(
                        color: selected ? sel.title : (off ? p.textMuted : p.textPrimary),
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                    ),
                    if (option.note != null)
                      Text(option.note!, textAlign: TextAlign.center, style: AtlasText.subtitle.copyWith(color: selected ? sel.body : p.textSecondary)),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
