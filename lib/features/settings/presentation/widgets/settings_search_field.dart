// Campo di ricerca fisso in cima alle impostazioni (stile di AtlasTextField),
// con i margini della pagina (AtlasPageInset) e la "x" per svuotarlo.
// Riusato in Lingua (04/12/2026): [hintText] diverso e [padded] = false dentro le sottopagine.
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
  });

  final ValueChanged<String> onChanged;

  /// Testo grigio nel campo; se manca "Cerca nelle impostazioni".
  final String? hintText;

  /// false = senza margini (la sottopagina li ha già).
  final bool padded;

  @override
  State<SettingsSearchField> createState() => _SettingsSearchFieldState();
}

class _SettingsSearchFieldState extends State<SettingsSearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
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
        onChanged: (q) {
          widget.onChanged(q);
          setState(() {});
        },
        style: TextStyle(color: context.atlas.textPrimary),
        decoration: InputDecoration(
          hintText: widget.hintText ?? context.l10n.settingsSearchHint,
          hintStyle: TextStyle(color: context.atlas.textMuted),
          prefixIcon: Icon(Icons.search, color: context.atlas.textMuted),
          suffixIcon: _controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: context.l10n.settingsSearchClear,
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
