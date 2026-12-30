// COMPENDIO — sezione MAPPA DEL MULTIVERSO (29/12/2026, Parte 5), sopra il testo della voce
// generale dei piani (data.group == "overview"). Si vede SOLO se i file privati della mappa sono
// sul dispositivo (chi è nella lista del gruppo): per tutti gli altri non c'è niente.
// Computer (larghezza ≥ AtlasLayout.computerMinWidth): una mappa sola; telefono e tablet: tre
// viste a linguette (Piani interni, Piani esterni, Città portale), stesse linguette della classe.
// Al tocco: anello sul simbolo (zone_map.dart) e scheda sotto la mappa (plane_card.dart).
// Sotto, l'elenco dei luoghi della vista, che segue la misura del testo (con testo al 200 %
// la mappa resta della sua misura e si ingrandisce con due dita).
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/widgets/icons/private_pictures.dart';
import '../../../core/widgets/maps/zone_map.dart';
import 'multiverse_map.dart';
import 'plane_card.dart';

class MultiverseMapSection extends StatefulWidget {
  const MultiverseMapSection({super.key});

  @override
  State<MultiverseMapSection> createState() => _MultiverseMapSectionState();
}

class _MultiverseMapSectionState extends State<MultiverseMapSection> {
  String _phoneView = phoneMapViews.first;
  String? _selected;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: PrivatePictures.files,
        builder: (context, files, _) {
          final data = MultiverseMapData.load(files);
          if (data == null) return const SizedBox.shrink();
          return LayoutBuilder(builder: (context, c) => _map(context, data, files, c.maxWidth));
        },
      );

  Widget _map(BuildContext context, MultiverseMapData data, Map files, double width) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final light = Theme.of(context).brightness == Brightness.light;
    final computer = width >= AtlasLayout.computerMinWidth && data.views.containsKey(computerMapView);
    final view = computer ? computerMapView : _phoneView;
    final bytes = MultiverseMapData.image(files.cast(), view, light);
    if (bytes == null || !data.views.containsKey(view)) return const SizedBox.shrink();
    final (w, h) = data.size(view);
    final zones = data.zones(view, lang);
    final names = {
      'interni': l10n.planeViewInner,
      'esterni': l10n.planeViewOuter,
      'terre': l10n.planeViewGates,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: AtlasSpacing.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!computer) ...[
          SingleChildScrollView(
            key: const Key('plane-views'),
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final v in phoneMapViews) ...[
                if (v != phoneMapViews.first) const SizedBox(width: AtlasSpacing.sm),
                ChoiceChip(
                  key: Key('plane-view-$v'),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  showCheckmark: false,
                  label: Text(names[v] ?? v),
                  selected: v == view,
                  onSelected: (_) => setState(() {
                    _phoneView = v;
                    _selected = null;
                  }),
                ),
              ],
            ]),
          ),
          const SizedBox(height: AtlasSpacing.sm),
        ],
        Semantics(
          label: l10n.planeMapLabel,
          child: ZoneMap(
            key: Key('plane-map-$view'),
            image: MemoryImage(bytes),
            width: w,
            height: h,
            zones: zones,
            labels: data.labels(view, lang, light),
            selected: _selected,
            onSelect: (z) => setState(() => _selected = z.key),
          ),
        ),
        if (_selected != null) ...[
          const SizedBox(height: AtlasSpacing.sm),
          PlaneCard(data: data, zoneKey: _selected!),
        ],
        const SizedBox(height: AtlasSpacing.sm),
        // Elenco dei luoghi della vista: stessa scelta del tocco sulla mappa, testo che si ingrandisce.
        Wrap(spacing: AtlasSpacing.xs, runSpacing: AtlasSpacing.xs, children: [
          for (final z in zones)
            ChoiceChip(
              key: Key('plane-zone-${z.key}'),
              materialTapTargetSize: MaterialTapTargetSize.padded,
              showCheckmark: false,
              label: Text(z.label),
              selected: z.key == _selected,
              onSelected: (_) => setState(() => _selected = z.key),
            ),
        ]),
      ]),
    );
  }
}
