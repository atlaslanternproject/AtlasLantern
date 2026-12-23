// UNICO pop-up per scrivere un numero intero (F5.3, 22/12/2026): Forza, monete,
// quantità. Nel pop-up comune (atlas_popup.dart): titolo, messaggio facoltativo, campo
// numerico, Annulla / conferma. Fuori da [min]–[max] il campo dice perché e la conferma
// non chiude. Restituisce il numero, o null se si annulla o si tocca fuori.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../l10n/l10n_extension.dart';
import '../../theme/atlas_spacing.dart';
import '../feedback/atlas_popup.dart';
import 'atlas_text_field.dart';

Future<int?> showAtlasNumberInput(
  BuildContext context, {
  required String title,
  required int initial,
  required int min,
  required int max,
  String? message,
  String? confirmText,
}) =>
    showAtlasPopup<int>(
      context,
      (_) => _NumberPopup(
        title: title,
        message: message,
        initial: initial,
        min: min,
        max: max,
        confirmText: confirmText,
      ),
    );

class _NumberPopup extends StatefulWidget {
  const _NumberPopup({
    required this.title,
    required this.initial,
    required this.min,
    required this.max,
    this.message,
    this.confirmText,
  });

  final String title;
  final String? message;
  final int initial;
  final int min;
  final int max;
  final String? confirmText;

  @override
  State<_NumberPopup> createState() => _NumberPopupState();
}

class _NumberPopupState extends State<_NumberPopup> {
  late final _controller = TextEditingController(text: '${widget.initial}');
  bool _wrong = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirm() {
    final n = int.tryParse(_controller.text.trim());
    if (n == null || n < widget.min || n > widget.max) {
      setState(() => _wrong = true);
      return;
    }
    Navigator.pop(context, n);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AtlasPopup(
      title: widget.title,
      message: widget.message,
      content: Padding(
        padding: const EdgeInsets.only(top: AtlasSpacing.md),
        child: AtlasTextField(
          key: const Key('number-input'),
          controller: _controller,
          hintText: '${widget.min}–${widget.max}',
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          errorText: _wrong ? l10n.commonNumberRange(widget.min, widget.max) : null,
          onSubmitted: (_) => _confirm(),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.commonCancel)),
        AtlasPopupButton(
          key: const Key('number-confirm'),
          text: widget.confirmText ?? l10n.commonConfirm,
          onPressed: _confirm,
        ),
      ],
    );
  }
}
