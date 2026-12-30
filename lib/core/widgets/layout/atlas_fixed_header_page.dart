// Pagina con INTESTAZIONE FISSA (decisione del 02/12/2026): titolo, sottotitolo e
// freccia indietro restano in alto, scorre solo il contenuto sotto.
// UNICO componente per: Impostazioni, tutte le sottopagine, "Scegli il dado", ritaglio.
// Margini e larghezza massima da atlas_layout.dart (telefono · tablet · computer):
// il contenuto legge il margine con AtlasPageInset.of(context).
// [onBack] null = niente freccia (es. Impostazioni, che è una scheda della navigazione).
// [backgroundColor]: tinta unita al posto della sfumatura Atlas (es. carosello dei dadi).
// [fullWidth]: contenuto a tutta larghezza (dadi, ritaglio), senza il massimo degli elenchi.
// [contentWidth]: larghezza del contenuto calcolata dalla pagina (es. griglia della
// Biblioteca), centrata; titolo e contenuto restano allineati.
// [trailing] e [titleReplacement] (22/12/2026): comandi nell'intestazione e campo al posto
// del titolo (vedi atlas_settings_header.dart); senza, la pagina è identica a prima.
// [scrollsWithBody] (23/12/2026, DA-CONFERMARE n. 40): l'intestazione scorre con il
// contenuto, per quando non resterebbe spazio sotto (testo grande su telefono stretto).
// Il contenuto allora non deve scorrere da solo (altezza propria). Spento = come prima.
// [compactOnPhone] (30/12/2026, creazione): intestazione bassa sul telefono. Spento = come prima.
import 'package:flutter/material.dart';
import '../../theme/atlas_layout.dart';
import '../navigation/atlas_settings_header.dart';
import 'atlas_background.dart';
import 'atlas_page_inset.dart';

class AtlasFixedHeaderPage extends StatelessWidget {
  const AtlasFixedHeaderPage({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.onBack,
    this.backgroundColor,
    this.fullWidth = false,
    this.contentWidth,
    this.trailing,
    this.titleReplacement,
    this.scrollsWithBody = false,
    this.compactOnPhone = false,
  });

  /// true = sul telefono titolo più piccolo e meno spazio sopra e sotto.
  final bool compactOnPhone;

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;

  /// Contenuto sotto l'intestazione (di solito una lista che scorre).
  final Widget body;
  final Color? backgroundColor;
  final bool fullWidth;

  /// Larghezza del contenuto data la larghezza disponibile (null = misure degli elenchi).
  final double Function(double available)? contentWidth;

  /// Comandi a destra del titolo (facoltativi).
  final HeaderTrailingBuilder? trailing;

  /// Al posto di titolo e sottotitolo (facoltativo, es. campo di ricerca).
  final Widget? titleReplacement;

  /// true = intestazione e contenuto scorrono insieme (vedi sopra).
  final bool scrollsWithBody;

  @override
  Widget build(BuildContext context) {
    final content = SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => AtlasPageInset(
          inset: contentWidth == null
              ? AtlasPageInset.compute(context, constraints.maxWidth, fullWidth: fullWidth)
              : (constraints.maxWidth - contentWidth!(constraints.maxWidth)) / 2,
          child: Builder(builder: (context) {
            final header = AtlasSettingsHeader(
              title: title,
              subtitle: subtitle,
              onBack: onBack,
              trailing: trailing,
              titleReplacement: titleReplacement,
              compact: compactOnPhone && AtlasLayout.isPhone(context),
            );
            if (scrollsWithBody) return SingleChildScrollView(child: Column(children: [header, body]));
            return Column(children: [header, Expanded(child: body)]);
          }),
        ),
      ),
    );
    return Scaffold(
      backgroundColor: backgroundColor,
      body: backgroundColor == null ? AtlasBackground(child: content) : content,
    );
  }
}
