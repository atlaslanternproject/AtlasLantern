// PERSONAGGI — pop-up "Nuovo personaggio" e "Modifica personaggio" (F5.3, 22/12/2026).
// Nome (massimo 40 caratteri, non vuoto), Forza (1–30, REG001, con − e + o scritta a mano
// toccando il numero) e taglia (6 taglie, REG031). Un solo pop-up per creare e
// modificare: con [initial] è una modifica. Restituisce il CharacterBase scelto, o null.
// Personaggio creato con la guida (30/12/2026): qui si cambia solo il nome; punteggi e taglia
// vengono dalle scelte fatte (classe, background, specie) e cambiarli a mano le romperebbe.
// Nessuna regola qui: limiti da character_limits.dart e dalle regole di lib/rules/.
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../core/widgets/inputs/atlas_number_popup.dart';
import '../../../core/widgets/inputs/atlas_number_stepper.dart';
import '../../../core/widgets/inputs/atlas_text_field.dart';
import '../../../rules/rules.dart';
import '../domain/character.dart';
import '../domain/character_limits.dart';
import 'character_labels.dart';

Future<CharacterBase?> showCharacterForm(BuildContext context, {CharacterBase? initial, Widget? portrait, Widget? extra}) =>
    showAtlasPopup<CharacterBase>(context, (_) => _CharacterForm(initial: initial, portrait: portrait, extra: extra));

class _CharacterForm extends StatefulWidget {
  const _CharacterForm({this.initial, this.portrait, this.extra});

  final CharacterBase? initial;

  /// Anteprima e pulsanti del ritratto (portrait_editor.dart); null = un personaggio nuovo.
  final Widget? portrait;

  /// In fondo, dopo i campi ("Annulla l'ultima salita", level_undo_section.dart).
  final Widget? extra;

  @override
  State<_CharacterForm> createState() => _CharacterFormState();
}

class _CharacterFormState extends State<_CharacterForm> {
  late final _name = TextEditingController(text: widget.initial?.name ?? '');
  late int _strength = widget.initial?.strength ?? defaultStrength;
  late CreatureSize _size = widget.initial?.size ?? CreatureSize.medium;
  bool _nameMissing = false;

  /// Costruito con la guida: Forza e taglia non si toccano da qui.
  late final bool _built = widget.initial?.build.classes.isNotEmpty ?? false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameMissing = true);
      return;
    }
    final base = (widget.initial ?? CharacterBase(name: name)).copyWith(name: name, strength: _strength, size: _size);
    Navigator.pop(context, base);
  }

  Future<void> _typeStrength() async {
    final n = await showAtlasNumberInput(
      context,
      title: context.l10n.characterFormStrength,
      message: context.l10n.characterFormStrengthHelp,
      initial: _strength,
      min: minAbilityScore,
      max: maxAbilityScore,
    );
    if (n != null && mounted) setState(() => _strength = n);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final label = AtlasText.optionTitle.copyWith(color: p.textPrimary);
    final help = AtlasText.subtitle.copyWith(color: p.textSecondary);
    return AtlasPopup(
      title: widget.initial == null ? l10n.characterNew : l10n.characterFormEditTitle,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AtlasSpacing.md),
          ?widget.portrait,
          AtlasTextField(
            key: const Key('character-name'),
            controller: _name,
            hintText: l10n.characterFormName,
            maxLength: maxCharacterNameLength,
            errorText: _nameMissing ? l10n.characterFormNameEmpty : null,
            onChanged: (_) => _nameMissing ? setState(() => _nameMissing = false) : null,
          ),
          if (_built)
            Text(l10n.characterFormBuilt, key: const Key('character-built-note'), style: help)
          else ...[
            const SizedBox(height: AtlasSpacing.sm),
            Text(l10n.characterFormStrength, style: label),
            Text(l10n.characterFormStrengthHelp, style: help),
            Center(
              child: AtlasNumberStepper(
                key: const Key('character-strength'),
                value: _strength,
                min: minAbilityScore,
                max: maxAbilityScore,
                decreaseLabel: l10n.characterFormStrengthDown,
                increaseLabel: l10n.characterFormStrengthUp,
                valueLabel: '${l10n.characterFormStrength} $_strength',
                onChanged: (v) => setState(() => _strength = v),
                onTapValue: _typeStrength,
              ),
            ),
            const SizedBox(height: AtlasSpacing.sm),
            Text(l10n.characterFormSize, style: label),
            const SizedBox(height: AtlasSpacing.xs),
            Wrap(
              spacing: AtlasSpacing.sm,
              runSpacing: AtlasSpacing.xs,
              children: [
                for (final s in CreatureSize.values)
                  ChoiceChip(
                    key: Key('character-size-${s.name}'),
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    label: Text(sizeLabel(l10n, s)),
                    selected: s == _size,
                    onSelected: (_) => setState(() => _size = s),
                  ),
              ],
            ),
          ],
          ?widget.extra,
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.commonCancel)),
        AtlasPopupButton(
          key: const Key('character-form-save'),
          text: widget.initial == null ? l10n.characterFormCreate : l10n.characterFormSave,
          onPressed: _save,
        ),
      ],
    );
  }
}
