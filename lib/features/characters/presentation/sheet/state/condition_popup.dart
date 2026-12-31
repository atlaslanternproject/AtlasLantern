// SCHEDA, STATO DI GIOCO — il pop-up "Condizioni" (disegno, 31/12/2026): griglia con le icone della
// Biblioteca, durata scritta a mano (facoltativa) e la regola della condizione scelta.
import 'package:flutter/material.dart';
import '../../../../../compendium/domain/compendium_entry.dart';
import '../../../../../compendium/presentation/entry_icon.dart';
import '../../../../../compendium/presentation/entry_text.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_radius.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../../core/widgets/inputs/atlas_text_field.dart';
import '../../../../../rules/rules.dart';
import '../../../../creation/domain/creation_catalog.dart';
import '../../../domain/character_limits.dart';

typedef ConditionPick = ({String code, String duration});

/// [active] = quelle già segnate: si possono cambiare di durata.
Future<ConditionPick?> showConditionPopup(BuildContext context, CreationCatalog catalog, {required Map<String, String> active, required bool exhausted}) =>
    showAtlasPopup<ConditionPick>(context, (_) => _ConditionPopup(catalog: catalog, active: active, exhausted: exhausted));

class _ConditionPopup extends StatefulWidget {
  const _ConditionPopup({required this.catalog, required this.active, required this.exhausted});

  final CreationCatalog catalog;
  final Map<String, String> active;
  final bool exhausted;

  @override
  State<_ConditionPopup> createState() => _ConditionPopupState();
}

class _ConditionPopupState extends State<_ConditionPopup> {
  final _duration = TextEditingController();
  String? _code;

  @override
  void dispose() {
    _duration.dispose();
    super.dispose();
  }

  void _pick(String code) => setState(() {
        _code = code;
        _duration.text = widget.active[code] ?? '';
      });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n, p = context.atlas, lang = Localizations.localeOf(context).languageCode;
    final entries = [for (final c in Condition.values) ?widget.catalog.byId[c.code]]..sort((a, b) => a.displayName(lang).compareTo(b.displayName(lang)));
    final chosen = _code == null ? null : widget.catalog.byId[_code];
    Widget tile(CompendiumEntry e) {
      final on = e.id == _code, marked = widget.active.containsKey(e.id) || (e.id == Condition.exhaustion.code && widget.exhausted);
      return Semantics(
        button: true,
        selected: on,
        child: Material(
          color: on ? Color.alphaBlend(p.primary.withValues(alpha: .25), p.surface) : p.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.md), side: BorderSide(color: on ? p.primary : (marked ? p.gold : p.border))),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('condition-${e.id}'),
            onTap: () => _pick(e.id),
            child: Padding(
              padding: const EdgeInsets.all(AtlasSpacing.xs),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                EntryIcon(entry: e, size: 44),
                const SizedBox(height: AtlasSpacing.xs),
                FittedBox(fit: BoxFit.scaleDown, child: Text(e.displayName(lang), maxLines: 1, style: AtlasText.subtitle.copyWith(color: p.textPrimary, height: 1.2))),
              ]),
            ),
          ),
        ),
      );
    }

    return AtlasPopup(
      title: l10n.playConditionsPopup,
      content: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: AtlasSpacing.sm),
        for (var i = 0; i < entries.length; i += 3)
          Padding(
            padding: const EdgeInsets.only(bottom: AtlasSpacing.xs),
            child: IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (var k = i; k < i + 3; k++) ...[
                  if (k > i) const SizedBox(width: AtlasSpacing.xs),
                  Expanded(child: k < entries.length ? ConstrainedBox(constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget), child: tile(entries[k])) : const SizedBox()),
                ],
              ]),
            ),
          ),
        if (chosen != null) ...[
          if (_code != Condition.exhaustion.code) ...[
            const SizedBox(height: AtlasSpacing.sm),
            Text(l10n.playDuration, style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold)),
            const SizedBox(height: AtlasSpacing.xs),
            AtlasTextField(key: const Key('condition-duration'), controller: _duration, hintText: l10n.playDurationHint, maxLength: maxDurationLength),
          ],
          const SizedBox(height: AtlasSpacing.sm),
          EntryText(chosen.textIn(lang) ?? chosen.textIn('en') ?? ''),
        ],
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.commonCancel)),
        AtlasPopupButton(
          key: const Key('condition-apply'),
          text: l10n.playApply,
          onPressed: _code == null ? null : () => Navigator.pop(context, (code: _code!, duration: _duration.text.trim())),
        ),
      ],
    );
  }
}
