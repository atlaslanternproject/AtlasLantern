// CREAZIONE — "Libro, preparato o conosciuto?" (mockup "crea-incantesimi"): riquadro oro con
// "Cosa vuol dire?", che apre le definizioni di trucchetto (REG059), incantesimi preparati
// (REG067) e, per chi lo ha, libro (REG069): lo stesso testo delle regole in Biblioteca.
import 'package:flutter/material.dart';
import '../../../compendium/domain/glossary.dart';
import '../../../compendium/presentation/entry_text.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../domain/creation_view.dart';

class CreationSpellHelp extends StatelessWidget {
  const CreationSpellHelp({super.key, required this.view});

  final CreationView view;

  void _open(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final rules = ['REG059', 'REG067', if (view.choice('book') != null) 'REG069'];
    showAtlasPopup<void>(
      context,
      (popup) => AtlasPopup(
        title: popup.l10n.creationSpellHelpTitle,
        content: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final id in rules)
            if (view.catalog.byId[id] case final e?) ...[
              Text(e.displayName(lang), style: AtlasText.optionTitle.copyWith(color: popup.atlas.gold)),
              if (ruleDefinition(e, lang) case final t?) EntryText(t),
              const SizedBox(height: AtlasSpacing.sm),
            ],
        ]),
        actions: [AtlasPopupButton(text: popup.l10n.commonUnderstood, onPressed: () => Navigator.pop(popup))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    return Container(
      padding: const EdgeInsets.all(AtlasSpacing.md),
      decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(AtlasRadius.md), border: Border.all(color: p.gold)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Icon(Icons.menu_book_outlined, color: p.gold),
          const SizedBox(width: AtlasSpacing.sm),
          Expanded(child: Text(context.l10n.creationSpellHelpTitle, style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold))),
        ]),
        const SizedBox(height: AtlasSpacing.sm),
        OutlinedButton(
          key: const Key('creation-spell-help'),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget)),
          onPressed: () => _open(context),
          child: Text(context.l10n.creationSpellHelpButton),
        ),
      ]),
    );
  }
}
