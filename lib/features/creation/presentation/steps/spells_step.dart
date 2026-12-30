// CREAZIONE GUIDATA — passo 7 INCANTESIMI (mockup "crea-incantesimi"): trucchetti, libro (solo
// per le classi che lo hanno, REG069) e incantesimi preparati del 1° livello (REG067), con il
// selettore comune (creation_spell_picker.dart); "Libro, preparato o conosciuto?" con le
// definizioni delle regole; sotto, ciò che arriva già pronto da talenti, specie e privilegi con
// la provenienza. Sul computer la scheda dell'incantesimo toccato sta a destra e segue lo
// scorrimento; sul telefono compare sotto la riga toccata. Chi non lancia incantesimi lo legge qui e il passo è già completo.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../domain/creation_steps.dart';
import '../../domain/creation_view.dart';
import '../creation_choice_section.dart';
import '../creation_layout.dart';
import '../creation_notice.dart';
import '../creation_spell_card.dart';
import '../creation_spell_help.dart';
import '../creation_spell_sources.dart';

class SpellsStep extends StatefulWidget {
  const SpellsStep({super.key, required this.view, required this.onChange});

  final CreationView view;
  final DraftChange onChange;

  @override
  State<SpellsStep> createState() => _SpellsStepState();
}

class _SpellsStepState extends State<SpellsStep> {
  /// Ultimo incantesimo toccato (scheda a destra, solo computer).
  String? _shown;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final view = widget.view;
    final format = AtlasLayout.formFactor(MediaQuery.sizeOf(context).width);
    final phone = format == AtlasFormFactor.phone;
    final muted = AtlasText.body.copyWith(color: context.atlas.textSecondary);
    if (view.cls == null) return CreationNotice(title: l10n.creationNeedsStep(l10n.creationStepName('classe')));
    final choices = view.choicesOf(CreationStep.incantesimi);
    final sources = CreationSpellSources(view: view);
    if (choices.isEmpty) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        CreationNotice(info: true, title: l10n.creationNoSpells),
        const SizedBox(height: AtlasSpacing.md),
        sources,
      ]);
    }
    final help = CreationSpellHelp(view: view);
    final shown = view.catalog.byId[_shown];
    final gap = SizedBox(height: phone ? AtlasSpacing.sm : AtlasSpacing.md);
    final hint = !phone || !choices.every(view.choiceDone);
    return CreationTwoPanes(
      follow: true,
      side: format != AtlasFormFactor.computer
          ? null
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              help,
              if (shown != null) ...[gap, CreationSpellCard(entry: shown)],
            ]),
      main: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (hint) Text(l10n.creationSpellHint, style: muted.copyWith(height: 1.2)),
        for (final c in choices) ...[
          if (hint && c.from.isNotEmpty && c.id == 'prepared' && view.choice('book') != null)
            Padding(padding: const EdgeInsets.only(top: AtlasSpacing.sm), child: Text(l10n.creationPreparedFromBook, style: muted.copyWith(height: 1.2))),
          CreationChoiceSection(
            key: ValueKey(c.id),
            view: view,
            choice: c,
            onChange: widget.onChange,
            onShown: format == AtlasFormFactor.computer ? (id) => setState(() => _shown = id) : null,
          ),
          if (!phone) gap,
        ],
        if (phone) gap,
        sources,
        if (format != AtlasFormFactor.computer) ...[gap, help],
      ]),
    );
  }
}
