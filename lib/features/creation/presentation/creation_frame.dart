// CREAZIONE — la CORNICE della scheda (disegni "crea-aspetto" e "crea-dettagli"), UNICA per i
// passi 8 e 9 (30/12/2026): bordo oro, etichetta in basso e, per i testi lunghi, un rombo oro a
// metà dei due lati. [CreationTextFrame] è la cornice con dentro il campo da scrivere:
// - il conto dei caratteri compare solo vicino al limite; oltre il limite non si scrive;
// - mentre si scrive la bozza si salva da sola dopo una pausa ([onChanged] → updateLater);
// - toccare un punto qualunque della cornice apre la tastiera (area grande).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';

/// Lato del rombo (se troppo grande: cambiare qui).
const double _diamond = 9;

/// Il conto compare quando resta meno di questa parte del limite.
const double _counterShare = .1;

class CreationFrame extends StatelessWidget {
  const CreationFrame({super.key, required this.child, required this.label, this.diamonds = true});

  final Widget child;
  final String label;
  final bool diamonds;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    Widget mark() => Transform.rotate(angle: .785, child: Container(width: _diamond, height: _diamond, color: p.gold));
    return Stack(clipBehavior: Clip.none, children: [
      Container(
        width: double.infinity,
        // Le caselle corte sono basse, come nel disegno.
        padding: diamonds ? const EdgeInsets.all(AtlasSpacing.sm2) : const EdgeInsets.fromLTRB(AtlasSpacing.sm2, 0, AtlasSpacing.sm2, AtlasSpacing.sm),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(AtlasRadius.md),
          border: Border.all(color: p.gold),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          child,
          if (!diamonds) Divider(height: AtlasSpacing.sm, color: p.border),
          if (diamonds) const SizedBox(height: AtlasSpacing.sm),
          ExcludeSemantics(
            // Un'etichetta di una parola sola si stringe invece di spezzarsi ("Carnagione").
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, textAlign: TextAlign.center, style: AtlasText.subtitle.copyWith(color: p.gold, fontWeight: FontWeight.bold).withTitleFont(context)),
            ),
          ),
        ]),
      ),
      if (diamonds) ...[
        Positioned(left: -_diamond / 2, top: 0, bottom: 0, child: Center(widthFactor: 1, child: mark())),
        Positioned(right: -_diamond / 2, top: 0, bottom: 0, child: Center(widthFactor: 1, child: mark())),
      ],
    ]);
  }
}

/// Ferma la scrittura al limite, contando come il server (e senza spezzare un'emoji).
class _Limit extends TextInputFormatter {
  const _Limit(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue now) {
    if (now.text.length <= max) return now;
    if (old.text.length >= max) return old;
    final out = StringBuffer();
    for (final c in now.text.characters) {
      if (out.length + c.length > max) break;
      out.write(c);
    }
    return TextEditingValue(text: '$out', selection: TextSelection.collapsed(offset: out.length));
  }
}

class CreationTextFrame extends StatefulWidget {
  const CreationTextFrame({
    super.key,
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
    this.lines = 1,
    this.framed = true,
  });

  final String label;
  final String value;
  final int max;
  final ValueChanged<String> onChanged;

  /// Righe visibili da vuoto; con più di una il campo cresce con il testo.
  final int lines;

  /// false = solo il campo (dentro una riga chiusa che ha già il titolo).
  final bool framed;

  @override
  State<CreationTextFrame> createState() => _CreationTextFrameState();
}

class _CreationTextFrameState extends State<CreationTextFrame> {
  late final _text = TextEditingController(text: widget.value);
  final _focus = FocusNode();

  @override
  void didUpdateWidget(CreationTextFrame old) {
    super.didUpdateWidget(old);
    // La bozza è cambiata da fuori (letta dal dispositivo, sostituita): si mostra quella nuova.
    if (widget.value != _text.text) _text.text = widget.value;
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final long = widget.lines > 1;
    final left = widget.max - _text.text.length;
    final field = Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      Semantics(
        label: widget.label,
        child: TextField(
          controller: _text,
          focusNode: _focus,
          minLines: widget.lines,
          maxLines: long ? null : 1,
          keyboardType: long ? TextInputType.multiline : TextInputType.text,
          textInputAction: long ? TextInputAction.newline : TextInputAction.next,
          textCapitalization: TextCapitalization.sentences,
          textAlign: long ? TextAlign.start : TextAlign.center,
          // Con la tastiera aperta il campo resta in vista, con un po' di spazio sotto.
          scrollPadding: const EdgeInsets.all(AtlasSpacing.xl),
          inputFormatters: [_Limit(widget.max)],
          style: AtlasText.body.copyWith(color: p.textPrimary),
          decoration: InputDecoration(
            isDense: true,
            // Area da toccare di almeno 48 px anche con una riga sola.
            constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: AtlasSpacing.sm),
          ),
          onChanged: (t) {
            setState(() {});
            widget.onChanged(t);
          },
        ),
      ),
      if (left <= widget.max * _counterShare)
        Text(context.l10n.creationCharsLeft(left), textAlign: TextAlign.end, style: AtlasText.subtitle.copyWith(color: left == 0 ? p.error : p.textSecondary)),
    ]);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: _focus.requestFocus,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
        child: widget.framed ? CreationFrame(label: widget.label, diamonds: long, child: field) : field,
      ),
    );
  }
}
