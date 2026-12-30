// CREAZIONE — pop-up che chiede solo il nome ("Gioca subito così", 30/12/2026). Stesse regole del
// passo Dettagli: massimo 40 caratteri, gli spazi da soli non bastano. null = annullato.
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../core/widgets/inputs/atlas_text_field.dart';
import '../../characters/domain/character_limits.dart';
import '../domain/creation_steps.dart';

Future<String?> showCreationName(BuildContext context) => showAtlasPopup<String>(context, (_) => const _NamePopup());

class _NamePopup extends StatefulWidget {
  const _NamePopup();

  @override
  State<_NamePopup> createState() => _NamePopupState();
}

class _NamePopupState extends State<_NamePopup> {
  final _name = TextEditingController();
  bool _missing = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done() => hasName(_name.text) ? Navigator.pop(context, _name.text.trim()) : setState(() => _missing = true);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AtlasPopup(
      title: l10n.creationNameAsk,
      content: AtlasTextField(
        key: const Key('creation-name-field'),
        controller: _name,
        hintText: l10n.creationNameLabel,
        maxLength: maxCharacterNameLength,
        errorText: _missing ? l10n.characterFormNameEmpty : null,
        onChanged: (_) => _missing ? setState(() => _missing = false) : null,
        onSubmitted: (_) => _done(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.commonCancel)),
        AtlasPopupButton(key: const Key('creation-name-ok'), text: l10n.creationConfirm, onPressed: _done),
      ],
    );
  }
}
