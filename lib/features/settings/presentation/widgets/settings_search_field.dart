// Campo di ricerca fisso in cima alle impostazioni (stile di AtlasTextField),
// con i margini della pagina (AtlasPageInset) e la "x" per svuotarlo.
// Riusato in Lingua (04/12/2026): [hintText] diverso e [padded] = false dentro le sottopagine.
// Biblioteca (22/12/2026), facoltativi: [autofocus] e [onClose] = la "x" c'è sempre e, oltre a
// svuotare, chiude la ricerca; [closeLabel] = suo nome per il lettore di schermo.
// Ricerca ovunque (28/12/2026), facoltativi: [controller] (testo scritto dalla pagina, es. una
// ricerca recente) e [onSubmitted] (Invio). Senza, il campo è identico a prima.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/widgets/layout/atlas_page_inset.dart';

class SettingsSearchField extends StatefulWidget {
  const SettingsSearchField({
    super.key,
    required this.onChanged,
    this.hintText,
    this.padded = true,
    this.autofocus = false,
    this.onClose,
    this.closeLabel,
    this.controller,
    this.onSubmitted,
  });

  final ValueChanged<String> onChanged;

  /// Testo grigio nel campo; se manca "Cerca nelle impostazioni".
  final String? hintText;

  /// false = senza margini (la sottopagina li ha già).
  final bool padded;

  final bool autofocus;
  final VoidCallback? onClose;
  final String? closeLabel;
  final TextEditingController? controller;
  final ValueChanged<String>? onSubmitted;

  @override
  State<SettingsSearchField> createState() => _SettingsSearchFieldState();
}

class _SettingsSearchFieldState extends State<SettingsSearchField> {
  final _own = TextEditingController();
  TextEditingController get _controller => widget.controller ?? _own;

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
    widget.onClose?.call();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final inset = widget.padded ? AtlasPageInset.of(context) : 0.0;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AtlasRadius.md),
      borderSide: BorderSide(color: context.atlas.border),
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset),
      child: TextField(
        controller: _controller,
        autofocus: widget.autofocus,
        onSubmitted: widget.onSubmitted,
        onChanged: (q) {
          widget.onChanged(q);
          setState(() {});
        },
        style: TextStyle(color: context.atlas.textPrimary),
        decoration: InputDecoration(
          hintText: widget.hintText ?? context.l10n.settingsSearchHint,
          hintStyle: TextStyle(color: context.atlas.textMuted),
          prefixIcon: Icon(Icons.search, color: context.atlas.textMuted),
          suffixIcon: _controller.text.isEmpty && widget.onClose == null
              ? null
              : IconButton(
                  key: const Key('search-close'),
                  tooltip: widget.closeLabel ?? context.l10n.settingsSearchClear,
                  icon: Icon(Icons.close, color: context.atlas.textMuted),
                  onPressed: _clear,
                ),
          filled: true,
          fillColor: context.atlas.surface,
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: BorderSide(color: context.atlas.primary, width: 1.5),
          ),
        ),
      ),
    );
  }
}
