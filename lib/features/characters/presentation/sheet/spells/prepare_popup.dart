// SCHEDA, MAGIA — "Cambia i preparati" (31/12/2026, disegno "prepara"): conta quanti ne hai scelti, dice
// quando la classe lo permette e avvisa se superi il massimo, senza bloccare. Gli incantesimi sono in
// righe chiuse per livello. Dopo "Salva" si può annullare. Regole in domain/prepare_spells.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../compendium/domain/compendium_entry.dart';
import '../../../../../compendium/presentation/entry_icon.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../core/widgets/cards/atlas_fold_row.dart';
import '../../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../creation/domain/creation_catalog.dart';
import '../../../domain/character.dart';
import '../../../domain/character_validation.dart';
import '../../../domain/prepare_spells.dart';
import '../../../providers/character_actions.dart';
import '../../add/undo_popup.dart';
import '../sheet_edit.dart';

Future<void> showPrepareSpells(BuildContext context, WidgetRef ref, Character c, PrepareView view) async {
  final message = context.l10n.prepareDone;
  final actions = ref.read(characterActionsProvider);
  final after = await showAtlasPopup<Character>(context, (_) => _Prepare(character: c, view: view));
  if (after != null && context.mounted) await showDoneWithUndo(context, actions, message: message, before: c, after: after);
}

class _Prepare extends ConsumerStatefulWidget {
  const _Prepare({required this.character, required this.view});

  final Character character;
  final PrepareView view;

  @override
  ConsumerState<_Prepare> createState() => _PrepareState();
}

class _PrepareState extends ConsumerState<_Prepare> {
  late final Set<String> _chosen = {...widget.character.base.build.spells.prepared};
  bool _limit = false;

  void _save() {
    final after = prepareSpells(widget.character, widget.view, _chosen);
    if (validateCharacter(after).isNotEmpty) return setState(() => _limit = true);
    final saved = applyCharacterChange(ref, widget.character, (c) => prepareSpells(c, widget.view, _chosen));
    Navigator.pop(context, saved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final v = widget.view;
    final lang = Localizations.localeOf(context).languageCode;
    final over = _chosen.length > v.max;
    final byLevel = <int, List<CompendiumEntry>>{};
    for (final e in v.options) {
      (byLevel[CreationCatalog.spellLevel(e)] ??= []).add(e);
    }
    for (final l in byLevel.values) {
      l.sort((a, b) => a.displayName(lang).toLowerCase().compareTo(b.displayName(lang).toLowerCase()));
    }
    final muted = AtlasText.body.copyWith(color: p.textSecondary, height: 1.2);
    Widget row(CompendiumEntry e) => CheckboxListTile(
          key: Key('prepare-${e.id}'),
          contentPadding: EdgeInsets.zero,
          minTileHeight: AtlasLayout.minTouchTarget,
          secondary: EntryIcon(entry: e, size: 32),
          title: Text(e.displayName(lang), style: AtlasText.body.copyWith(color: p.textPrimary, height: 1.2)),
          value: _chosen.contains(e.id),
          onChanged: (on) => setState(() {
            _limit = false;
            on! ? _chosen.add(e.id) : _chosen.remove(e.id);
          }),
        );
    return AtlasPopup(
      title: l10n.prepareTitle,
      content: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l10n.prepareCount(_chosen.length, v.max),
            key: const Key('prepare-count'), textAlign: TextAlign.center, style: AtlasText.sectionTitle.copyWith(color: over ? p.warning : p.textPrimary)),
        const SizedBox(height: AtlasSpacing.sm),
        Text('${l10n.prepareFrom(v.book ? 'yes' : 'no')} ${l10n.prepareWhen(v.when.name)}', style: muted),
        if (v.options.isEmpty) ...[const SizedBox(height: AtlasSpacing.sm), AtlasErrorBox(message: l10n.prepareEmpty, info: true)],
        for (final MapEntry(key: level, value: list) in byLevel.entries) ...[
          const SizedBox(height: AtlasSpacing.sm),
          AtlasFoldRow(
            key: Key('prepare-level-$level'),
            title: l10n.sheetSpellLevel(level),
            preview: [for (final e in list) if (_chosen.contains(e.id)) e.displayName(lang)].join(', '),
            badge: Text('${list.where((e) => _chosen.contains(e.id)).length}', style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold)),
            initiallyOpen: byLevel.length == 1,
            child: Column(children: [for (final e in list) row(e)]),
          ),
        ],
        if (over) ...[const SizedBox(height: AtlasSpacing.sm), AtlasErrorBox(key: const Key('prepare-over'), message: l10n.prepareOver, info: true)],
        if (_limit) ...[const SizedBox(height: AtlasSpacing.sm), AtlasErrorBox(key: const Key('prepare-limit'), message: l10n.prepareLimit)],
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.commonCancel)),
        AtlasPopupButton(key: const Key('prepare-save'), text: l10n.characterFormSave, onPressed: _save),
      ],
    );
  }
}
