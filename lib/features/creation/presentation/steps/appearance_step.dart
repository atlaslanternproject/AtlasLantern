// CREAZIONE GUIDATA — passo 8 ASPETTO (disegno "crea-aspetto", come la seconda pagina della scheda
// 2014): nome e riassunto, sei caselle (età, altezza, peso, occhi, carnagione, capelli), l'aspetto
// a parole e la cornice del ritratto. Tutto facoltativo e scritto dal giocatore: l'app non
// propone mai un testo. Campi e lunghezze: storyLimits (character_story.dart).
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../characters/domain/character_story.dart';
import '../../domain/creation_view.dart';
import '../creation_choice_section.dart';
import '../creation_frame.dart';
import '../creation_layout.dart';
import '../creation_names.dart';
import '../creation_portrait.dart';
import '../creation_story_frames.dart';

/// Un campo di [CreationView.draft.story] nella sua cornice, uguale nei passi 8 e 9.
class StoryField extends StatelessWidget {
  const StoryField({super.key, required this.id, required this.view, required this.onWrite, this.lines = 1, this.framed = true});

  final String id;
  final CreationView view;
  final DraftChange onWrite;
  final int lines;
  final bool framed;

  @override
  Widget build(BuildContext context) => CreationTextFrame(
        key: Key('creation-story-$id'),
        label: context.l10n.creationStoryLabel(id),
        value: view.draft.story[id] ?? '',
        max: storyLimits[id]!,
        lines: lines,
        framed: framed,
        onChanged: (t) => onWrite((d) => d.withStory(id, t)),
      );
}

class AppearanceStep extends StatelessWidget {
  const AppearanceStep({super.key, required this.view, required this.onWrite});

  final CreationView view;
  final DraftChange onWrite;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final muted = AtlasText.subtitle.copyWith(color: p.textSecondary);
    return CreationTwoPanes(
      side: CreationPortrait(cls: view.cls),
      main: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        StoryNameCard(name: view.draft.name.trim(), who: CreationNames.of(context, view.catalog).who(view), field: (id) => StoryField(id: id, view: view, onWrite: onWrite)),
        const SizedBox(height: AtlasSpacing.sm2),
        StoryField(id: 'appearance', view: view, onWrite: onWrite, lines: AtlasLayout.isPhone(context) ? 2 : 3),
        const SizedBox(height: AtlasSpacing.sm),
        Text(l10n.creationAllOptional, style: muted),
      ]),
    );
  }
}
