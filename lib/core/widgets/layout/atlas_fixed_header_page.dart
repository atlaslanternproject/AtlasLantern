// Pagina con INTESTAZIONE FISSA (decisione del 02/12/2026): titolo, sottotitolo e
// freccia indietro restano in alto, scorre solo il contenuto sotto.
// UNICO componente per: Impostazioni, tutte le sottopagine, "Scegli il dado", ritaglio.
// Margini e larghezza massima da atlas_layout.dart (telefono · tablet · computer):
// il contenuto legge il margine con AtlasPageInset.of(context).
// [onBack] null = niente freccia (es. Impostazioni, che è una scheda della navigazione).
// [backgroundColor]: tinta unita al posto della sfumatura Atlas (es. carosello dei dadi).
// [fullWidth]: contenuto a tutta larghezza (dadi, ritaglio), senza il massimo degli elenchi.
import 'package:flutter/material.dart';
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
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;

  /// Contenuto sotto l'intestazione (di solito una lista che scorre).
  final Widget body;
  final Color? backgroundColor;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final content = SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => AtlasPageInset(
          inset: AtlasPageInset.compute(context, constraints.maxWidth,
              fullWidth: fullWidth),
          child: Column(
            children: [
              AtlasSettingsHeader(title: title, subtitle: subtitle, onBack: onBack),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
    return Scaffold(
      backgroundColor: backgroundColor,
      body: backgroundColor == null ? AtlasBackground(child: content) : content,
    );
  }
}
