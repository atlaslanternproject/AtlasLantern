// PERSONAGGI — pop-up "Aggiungi / Modifica oggetto personale" (F5.5b, 22/12/2026).
// Nome (massimo 40), peso di un pezzo nell'unità delle Impostazioni (kg o lb, anche con la
// virgola: 0,5) e, solo quando si aggiunge, quantità e dove metterlo (Addosso o un
// contenitore). Il peso si salva sempre in libbre, come i dati del manuale.
// Nessuna regola qui: controlli in personal_item.dart.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/format/atlas_formats.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../core/widgets/inputs/atlas_number_stepper.dart';
import '../../../../core/widgets/inputs/atlas_text_field.dart';
import '../../../settings/provider/regional_provider.dart';
import '../../domain/character.dart';
import '../../domain/character_limits.dart';
import '../../domain/inventory_tree.dart';
import '../../domain/personal_item.dart';
import '../../providers/character_providers.dart';
import '../sheet/sheet_edit.dart';
import 'item_label.dart';

/// Aggiunge (senza [itemId]) o modifica l'oggetto personale [itemId] di [c].
Future<void> showPersonalItemForm(BuildContext context, Character c, {String? itemId}) =>
    showAtlasPopup<void>(context, (_) => _PersonalForm(character: c, itemId: itemId));

class _PersonalForm extends ConsumerStatefulWidget {
  const _PersonalForm({required this.character, this.itemId});

  final Character character;
  final String? itemId;

  @override
  ConsumerState<_PersonalForm> createState() => _PersonalFormState();
}

class _PersonalFormState extends ConsumerState<_PersonalForm> {
  late final PersonalItem? _initial = widget.character.play.items[widget.itemId]?.personal;
  late final bool _pounds = ref.read(regionalProvider).weightUnit == weightPounds;
  late final _name = TextEditingController(text: _initial?.name ?? '');
  late final _weight = TextEditingController(text: _initial == null ? '' : _show(_initial.weightLb));
  int _quantity = 1;
  String? _containerId;
  bool _nameWrong = false;
  bool _weightWrong = false;

  String _show(double lb) {
    final v = _pounds ? lb : lb * kilogramsPerPound;
    return formatNumber(v, locale: ref.read(atlasFormatsProvider).locale);
  }

  @override
  void dispose() {
    _name.dispose();
    _weight.dispose();
    super.dispose();
  }

  void _save() {
    final raw = _weight.text.trim().replaceAll(',', '.');
    final typed = raw.isEmpty ? 0.0 : double.tryParse(raw);
    final lb = typed == null ? null : (_pounds ? typed : typed / kilogramsPerPound);
    final item = PersonalItem(name: _name.text.trim(), weightLb: lb ?? -1);
    setState(() {
      _nameWrong = item.name.isEmpty;
      _weightWrong = lb == null || lb < 0 || lb > maxPersonalWeightLb;
    });
    if (_nameWrong || _weightWrong) return;
    final id = widget.itemId;
    final c = ref.read(characterListProvider).value?.byId(widget.character.id) ?? widget.character;
    applyCharacterChange(ref, c, (c) => id == null
        ? addPersonalItem(c, item, quantity: _quantity, containerId: _containerId)
        : editPersonalItem(c, id, item));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final lang = Localizations.localeOf(context).languageCode;
    final lookup = ref.watch(catalogLookupProvider);
    final label = AtlasText.optionTitle.copyWith(color: p.textPrimary);
    final c = widget.character;
    final adding = widget.itemId == null;
    final unit = _pounds ? weightPounds : weightKilograms;
    final maxShown = _show(maxPersonalWeightLb);
    return AtlasPopup(
      title: adding ? l10n.personalItemAdd : l10n.personalItemEdit,
      message: l10n.personalItemHelp,
      content: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: AtlasSpacing.md),
        AtlasTextField(
          key: const Key('personal-name'),
          controller: _name,
          hintText: l10n.personalItemName,
          maxLength: maxCharacterNameLength,
          errorText: _nameWrong ? l10n.characterFormNameEmpty : null,
        ),
        const SizedBox(height: AtlasSpacing.sm),
        AtlasTextField(
          key: const Key('personal-weight'),
          controller: _weight,
          hintText: l10n.personalItemWeight(unit),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
          errorText: _weightWrong ? l10n.personalItemWeightWrong(maxShown) : null,
        ),
        if (adding) ...[
          const SizedBox(height: AtlasSpacing.sm),
          Text(l10n.inventoryAddQuantity, style: label),
          Center(
            child: AtlasNumberStepper(
              key: const Key('personal-quantity'),
              value: _quantity,
              min: 1,
              max: maxItemQuantity,
              decreaseLabel: l10n.inventoryLess,
              increaseLabel: l10n.inventoryMore,
              valueLabel: '${l10n.inventoryAddQuantity} $_quantity',
              onChanged: (v) => setState(() => _quantity = v),
            ),
          ),
          Text(l10n.inventoryAddWhere, style: label),
          Wrap(spacing: AtlasSpacing.sm, children: [
            ChoiceChip(
              materialTapTargetSize: MaterialTapTargetSize.padded,
              label: Text(l10n.inventoryOnPerson),
              selected: _containerId == null,
              onSelected: (_) => setState(() => _containerId = null),
            ),
            for (final id in moveTargets(c, null, lookup))
              ChoiceChip(
                key: Key('personal-where-$id'),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                label: Text(itemLabel(l10n, c.play.items[id]!, lookup, lang)),
                selected: _containerId == id,
                onSelected: (_) => setState(() => _containerId = id),
              ),
          ]),
        ],
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.commonCancel)),
        AtlasPopupButton(
          key: const Key('personal-save'),
          text: adding ? l10n.inventoryAddConfirm : l10n.characterFormSave,
          onPressed: _save,
        ),
      ],
    );
  }
}
