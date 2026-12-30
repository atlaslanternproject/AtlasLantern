// Intestazione delle pagine (freccia indietro facoltativa, titolo, sottotitolo).
// Pagine principali (senza freccia): a destra il simbolo della classe (Q11-5).
// Resta fissa in alto perché la usa AtlasFixedHeaderPage (layout/atlas_fixed_header_page.dart).
// 22/12/2026 (Biblioteca, comandi nell'intestazione), entrambi facoltativi:
// - [trailing]: comandi a destra del titolo; riceve la larghezza dell'intestazione, così
//   chi li disegna decide quanti ne stanno (es. category_header_actions.dart);
// - [titleReplacement]: widget al posto del titolo (es. il campo di ricerca); con [trailing]
//   il sottotitolo resta sotto, senza, sparisce anche lui.
// Con [trailing] il titolo sta su UNA riga (si rimpicciolisce se serve, mai spezzato a metà
// parola) e il sottotitolo va sotto, su tutta la larghezza: così i comandi non lo stringono.
// Senza questi due l'intestazione è identica a prima.
// [compact] (30/12/2026, creazione sul telefono): titolo più piccolo e meno spazio sopra e sotto.
import 'package:flutter/material.dart';
import '../../theme/atlas_typography.dart';
import '../../theme/atlas_palette.dart';
import '../../l10n/l10n_extension.dart';
import '../../theme/atlas_layout.dart';
import '../../theme/atlas_spacing.dart';
import '../layout/atlas_page_inset.dart';
import '../class_symbols/class_symbol_badge.dart';

/// Comandi a destra dell'intestazione, data la larghezza disponibile (senza margini).
typedef HeaderTrailingBuilder = Widget Function(BuildContext context, double width);

/// Spazio della freccia indietro (pulsante da 48 + spazio): serve a chi allinea con il titolo.
const double headerBackWidth = AtlasLayout.minTouchTarget + AtlasSpacing.sm;

/// Larghezza minima (con il testo normale) per tenere il sottotitolo accanto ai comandi.
const double _nearWidth = 320;

class AtlasSettingsHeader extends StatelessWidget {
  final String title;
  /// null = niente freccia indietro (pagine principali, es. Impostazioni).
  final VoidCallback? onBack;
  final String? subtitle;
  final HeaderTrailingBuilder? trailing;
  final Widget? titleReplacement;
  const AtlasSettingsHeader({
    super.key,
    required this.title,
    this.onBack,
    this.subtitle,
    this.trailing,
    this.titleReplacement,
    this.compact = false,
  });
  final bool compact;
  @override
  Widget build(BuildContext context) {
    // Margini laterali uguali a quelli dell'elenco sotto (atlas_layout.dart).
    final inset = AtlasPageInset.of(context);
    final titleStyle = (compact ? AtlasText.compactTitle : AtlasText.pageTitle).withTitleFont(context).copyWith(color: context.atlas.textPrimary);
    final titles = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: titleStyle,
        ),
        if (subtitle != null) ...[
          if (!compact) const SizedBox(height: AtlasSpacing.xs),
          Text(
            subtitle!,
            style: AtlasText.subtitle.copyWith(color: context.atlas.textSecondary),
          ),
        ],
      ],
    );
    // Con i comandi: titolo su una riga (rimpicciolito se non ci sta) e sottotitolo sotto.
    final oneLineTitle = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(title, maxLines: 1, style: titleStyle),
    );
    final subtitleText = Text(subtitle ?? '', style: AtlasText.subtitle.copyWith(color: context.atlas.textSecondary, height: compact ? 1.2 : null));
    // [compact] con i comandi: il sottotitolo sta subito sotto il titolo, se c'è posto accanto ai comandi.
    bool near(double width) => compact && subtitle != null && titleReplacement == null && width / MediaQuery.textScalerOf(context).scale(1) >= _nearWidth;
    Widget row(double width) => Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (onBack != null) ...[
              IconButton(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back_ios_new),
                color: context.atlas.textPrimary,
                tooltip: context.l10n.commonBack,
              ),
              const SizedBox(width: AtlasSpacing.sm),
            ],
            Expanded(
              child: titleReplacement ??
                  (trailing == null
                      ? titles
                      : near(width)
                          ? Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [oneLineTitle, subtitleText])
                          : oneLineTitle),
            ),
            if (trailing != null) trailing!(context, width),
            // Q11-5: simbolo grande della classe, solo nelle pagine principali.
            if (onBack == null) const ClassSymbolBadge(),
          ],
        );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset, vertical: compact ? AtlasSpacing.xs : AtlasSpacing.md),
      child: trailing == null
          ? row(0)
          : LayoutBuilder(
              builder: (context, box) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                row(box.maxWidth),
                if (subtitle != null && !near(box.maxWidth))
                  Padding(
                    // Allineato al titolo (dopo la freccia indietro).
                    padding: EdgeInsets.only(left: onBack == null ? 0 : headerBackWidth),
                    child: subtitleText,
                  ),
              ]),
            ),
    );
  }
}
