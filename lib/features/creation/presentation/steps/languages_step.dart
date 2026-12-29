// CREAZIONE GUIDATA — passo 4 LINGUE (mockup "crea-lingue", regola REG068): il Comune (sempre,
// già segnato) più due lingue standard a scelta, lette dalle voci visibili in Biblioteca (le
// rare non si scelgono qui). La frase sotto ricorda che in campagna è il DM a dire quali lingue
// servono: l'app non sceglie al posto del tavolo.
import 'package:flutter/material.dart';
import '../../../../compendium/domain/compendium_entry.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/cards/atlas_card.dart';
import '../../../../rules/rules.dart';
import '../../domain/creation_draft.dart';
import '../../domain/creation_options.dart';
import '../creation_widgets.dart';

class LanguagesStep extends StatelessWidget {
  const LanguagesStep({super.key, required this.draft, required this.visible, required this.onChange});

  final CreationDraft draft;
  final List<CompendiumEntry> visible;
  final ValueChanged<CreationDraft Function(CreationDraft)> onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final lang = Localizations.localeOf(context).languageCode;
    final all = creationEntries(visible, 'language', lang);
    final always = [for (final e in all) if (isEveryCharacterLanguage(e.data)) e];
    final choices = [for (final e in all) if (isStartingLanguageChoice(e.data)) e];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      CreationSectionTitle(l10n.creationLanguagesStandard, count: draft.languages.length, of: startingLanguagePicks),
      Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.xs, children: [
        for (final e in always)
          FilterChip(
            key: Key('creation-language-${e.id}'),
            materialTapTargetSize: MaterialTapTargetSize.padded,
            label: Text(l10n.creationLanguageAlways(e.displayName(lang))),
            selected: true,
            onSelected: null,
          ),
      ]),
      const SizedBox(height: AtlasSpacing.xs),
      CreationChips(
        keyPrefix: 'creation-language',
        options: [for (final e in choices) (e.id, e.displayName(lang))],
        selected: draft.languages,
        max: startingLanguagePicks,
        onChanged: (l) => onChange((d) => d.withLanguages(l)),
      ),
      const SizedBox(height: AtlasSpacing.md),
      AtlasCard(
        child: Text(l10n.creationLanguagesDm, style: AtlasText.body.copyWith(color: p.textSecondary)),
      ),
    ]);
  }
}
