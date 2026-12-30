// CREAZIONE — "Libro, preparato o conosciuto?" (disegno "crea-incantesimi"): riga chiusa che, aperta,
// mostra le definizioni di trucchetto (REG059), incantesimi preparati (REG067) e, per chi lo ha,
// libro (REG069): lo stesso testo delle regole in Biblioteca (30/12/2026: prima era un pop-up).
import 'package:flutter/material.dart';
import '../../../compendium/domain/glossary.dart';
import '../../../compendium/presentation/entry_text.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/cards/atlas_fold_row.dart';
import '../domain/creation_view.dart';

class CreationSpellHelp extends StatelessWidget {
  const CreationSpellHelp({super.key, required this.view});

  final CreationView view;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final lang = Localizations.localeOf(context).languageCode;
    return AtlasFoldRow(
      key: const Key('creation-spell-help'),
      leading: Icon(Icons.menu_book_outlined, color: p.gold),
      title: context.l10n.creationSpellHelpTitle,
      preview: context.l10n.creationSpellHelpButton,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final id in ['REG059', 'REG067', if (view.choice('book') != null) 'REG069'])
          if (view.catalog.byId[id] case final e?) ...[
            Text(e.displayName(lang), style: AtlasText.optionTitle.copyWith(color: p.gold)),
            if (ruleDefinition(e, lang) case final t?) EntryText(t),
            const SizedBox(height: AtlasSpacing.sm),
          ],
      ]),
    );
  }
}
