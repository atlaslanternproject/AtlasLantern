// SCHEDA — linguetta STORIA (disegno "scheda-storia", 30/12/2026): le stesse cornici della creazione
// (creation_story_frames.dart, creation_frame.dart) con i testi del personaggio, che si cambiano
// qui e si salvano da soli (story_draft.dart). Sono parole del giocatore: l'app non propone mai un
// testo. Sul telefono Aspetto, Alleati e Allineamento sono righe chiuse. "Tesoro" e "Le mie note"
// dei disegni non ci sono: non esistono nei dati salvati.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../core/widgets/cards/atlas_fold_row.dart';
import '../../../../creation/domain/creation_catalog.dart';
import '../../../../creation/presentation/creation_chips.dart';
import '../../../../creation/presentation/creation_frame.dart';
import '../../../../creation/presentation/creation_names.dart';
import '../../../../creation/presentation/creation_story_frames.dart';
import '../../../domain/character.dart';
import '../../../domain/character_story.dart';
import '../../../providers/character_actions.dart';
import '../../../providers/sheet_providers.dart';
import '../sheet_frame.dart';
import 'story_draft.dart';

class StoryTab extends ConsumerStatefulWidget {
  const StoryTab({super.key, required this.character, required this.editable});

  final Character character;
  final bool editable;

  @override
  ConsumerState<StoryTab> createState() => _StoryTabState();
}

class _StoryTabState extends ConsumerState<StoryTab> {
  // Presi subito: alla chiusura della pagina i provider non si possono più leggere.
  late final CharacterActions _actions = ref.read(characterActionsProvider);
  late final StoryDraft _draft = StoryDraft(widget.character, (before, after) => _actions.update(before, after));
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    _draft;
    _life = AppLifecycleListener(onInactive: _draft.flush);
  }

  @override
  void didUpdateWidget(StoryTab old) {
    super.didUpdateWidget(old);
    if (!identical(old.character, widget.character)) _draft.sync(widget.character);
  }

  @override
  void dispose() {
    _life.dispose();
    // Dopo il disegno in corso: salvare cambia l'elenco dei personaggi.
    Future.microtask(_draft.flush);
    super.dispose();
  }

  Widget _field(String id, {int lines = 1, bool framed = true}) {
    final label = context.l10n.creationStoryLabel(id), value = _draft.texts[id] ?? '';
    if (!widget.editable) {
      final text = SizedBox(
        width: double.infinity,
        child: Text(value.isEmpty ? '—' : value, textAlign: lines > 1 ? TextAlign.start : TextAlign.center, style: AtlasText.body.copyWith(color: context.atlas.textPrimary)),
      );
      return framed ? CreationFrame(label: label, diamonds: lines > 1, child: text) : text;
    }
    return CreationTextFrame(
      key: Key('sheet-story-$id'),
      label: label,
      value: value,
      max: storyLimits[id]!,
      lines: lines,
      framed: framed,
      onChanged: (t) => setState(() => _draft.write(id, t)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final CreationCatalog catalog = ref.watch(sheetCatalogProvider);
    final names = CreationNames.of(context, catalog);
    final wide = SheetFrame.isWide(context), phone = AtlasLayout.isPhone(context);
    final space = phone ? AtlasSpacing.sm : AtlasSpacing.md;
    final c = widget.character.base;
    final chosen = _draft.texts[storyAlignment] ?? '';
    final alignmentName = chosen.isEmpty ? null : names.alignment(chosen);
    final who = [
      if (catalog.entry(c.build.background?.id, 'background') case final bg?) bg.displayName(names.lang),
      ?alignmentName,
    ].join(', ');

    final alignment = widget.editable
        ? CreationChips(
            keyPrefix: 'sheet-alignment',
            columns: 3,
            options: [for (final a in alignmentCodes) CreationOption(a, names.alignment(a))],
            selected: [if (chosen.isNotEmpty) chosen],
            onChanged: (l) => setState(() => _draft.write(storyAlignment, l.firstOrNull ?? '', now: true)),
          )
        : Text(alignmentName ?? '—', style: AtlasText.body.copyWith(color: p.textPrimary));
    Widget fold(String id, IconData icon, String? preview, Widget child) => AtlasFoldRow(
          key: Key('sheet-fold-$id'),
          leading: Icon(icon, color: p.primary),
          title: l10n.creationStoryLabel(id),
          preview: (preview ?? '').isEmpty ? l10n.sheetStoryEmpty : preview,
          child: child,
        );
    final alignmentRow = fold(storyAlignment, Icons.explore_outlined, alignmentName, alignment);
    final traits = StoryTraitFrames(space: space, field: (id) => _field(id, lines: phone ? 2 : 3));
    final backstory = _field('backstory', lines: phone ? 2 : 4);
    final card = StoryNameCard(name: c.name, who: who, field: _field);
    final note = widget.editable ? Text(l10n.sheetStoryNote, style: AtlasText.subtitle.copyWith(color: p.textSecondary)) : null;

    Widget column(List<Widget> children) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final (i, w) in children.indexed) ...[if (i > 0) SizedBox(height: space), w],
        ]);
    if (!wide) {
      return column([
        card,
        traits,
        backstory,
        fold('appearance', Icons.face_outlined, _draft.texts['appearance'], _field('appearance', lines: 3, framed: false)),
        fold('allies', Icons.groups_outlined, _draft.texts['allies'], _field('allies', lines: 3, framed: false)),
        alignmentRow,
        ?note,
      ]);
    }
    // I rombi escono dalle cornici: un piccolo margine li tiene interi.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.xs),
      child: column([
        card,
        traits,
        backstory,
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _field('allies', lines: 3)),
          const SizedBox(width: AtlasSpacing.md),
          Expanded(child: _field('appearance', lines: 3)),
        ]),
        alignmentRow,
        ?note,
      ]),
    );
  }
}
