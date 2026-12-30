// CREAZIONE GUIDATA — riquadro della voce scelta (mockup "crea-classe": icona, nome, dati in
// chip e "Scopri di più"). Mostra SOLO dati del compendio; sotto il nome la presentazione breve
// (data.intro, frasi fisse approvate il 30/12/2026); "Testo in arrivo" se la voce non ha il testo nella lingua dell'app; il perché se
// mancano dati per i calcoli. "Scopri di più" apre la STESSA carta della Biblioteca
// (openEntryViewer). [children]: scelte del passo sotto i dati (abilità, aumenti…).
// Dal 30/12/2026, come nei disegni: in alto il panorama ([scene]) con l'emblema; dove il panorama
// non c'è (telefono, tranne la Classe: [sceneOnPhone]) icona tonda, nome e l'occhio per "Scopri di
// più".
import 'package:flutter/material.dart';
import '../../../compendium/domain/compendium_entry.dart';
import '../../../compendium/presentation/browse/entry_viewer.dart';
import '../../../compendium/presentation/entry_icon.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../domain/creation_options.dart';
import 'creation_fact.dart';
import 'creation_panorama.dart';
import 'creation_theme.dart';

/// Icona della voce in un cerchio con il bordo oro (disegni "crea-*").
class CreationRoundIcon extends StatelessWidget {
  const CreationRoundIcon({super.key, required this.entry, this.size = 60});

  final CompendiumEntry entry;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: p.background, border: Border.all(color: p.gold, width: 2)),
      child: EntryIcon(entry: entry, size: size * .6),
    );
  }
}

class CreationDetailCard extends StatelessWidget {
  const CreationDetailCard({super.key, required this.entry, this.facts = const [], this.stars = const {}, this.children = const [], this.scene, this.sceneOnPhone = false});

  final CompendiumEntry entry;

  /// Dati brevi in chip (es. "Dado Vita d6", "Intelligenza").
  final List<String> facts;

  /// Dati da segnare con la stella (la caratteristica primaria).
  final Set<String> stars;
  final CreationScene? scene;
  final bool sceneOnPhone;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final lang = Localizations.localeOf(context).languageCode;
    final muted = AtlasText.body.copyWith(color: p.textMuted, fontStyle: FontStyle.italic);
    final panorama = scene != null && (sceneOnPhone || !AtlasLayout.isPhone(context));
    final intro = switch (entry.introIn(lang)) {
      final t? => Text(t, key: const Key('creation-intro'), style: AtlasText.body.copyWith(color: p.textPrimary, height: 1.25)),
      _ => null,
    };
    void more() => openEntryViewer(context, [entry], 0);
    return CreationCard(
      key: Key('creation-detail-${entry.id}'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (panorama) ...[
          CreationPanorama(scene: scene!, emblem: (size) => CreationRoundIcon(entry: entry, size: size)),
          const SizedBox(height: AtlasSpacing.sm),
          Text(entry.displayName(lang), style: AtlasText.sectionTitle.copyWith(color: p.gold).withTitleFont(context)),
          if (intro != null) ...[const SizedBox(height: AtlasSpacing.xs), intro],
        ] else ...[
          Row(children: [
            CreationRoundIcon(entry: entry),
            const SizedBox(width: AtlasSpacing.sm2),
            Expanded(
              child: Text(
                entry.displayName(lang),
                style: AtlasText.sectionTitle.copyWith(color: p.gold).withTitleFont(context),
              ),
            ),
            const SizedBox(width: AtlasSpacing.sm),
            OutlinedButton(
              key: const Key('creation-more'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.square(AtlasLayout.minTouchTarget), padding: EdgeInsets.zero),
              onPressed: more,
              child: Icon(Icons.visibility_outlined, semanticLabel: l10n.creationMore),
            ),
          ]),
          if (intro != null) ...[const SizedBox(height: AtlasSpacing.sm), intro],
        ],
        if (entry.textIn(lang) == null) ...[
          const SizedBox(height: AtlasSpacing.xs),
          Text(l10n.creationTextComing, style: muted),
        ],
        if (creationUnusable(entry).isNotEmpty) ...[
          const SizedBox(height: AtlasSpacing.xs),
          Text(l10n.creationMissingData, key: const Key('creation-missing-data'), style: AtlasText.body.copyWith(color: p.error)),
        ],
        if (facts.isNotEmpty) ...[
          const SizedBox(height: AtlasSpacing.sm),
          Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.xs, children: [
            for (final f in facts) CreationFact(f, star: stars.contains(f)),
          ]),
        ],
        ...children,
        if (panorama) ...[
          const SizedBox(height: AtlasSpacing.sm),
          OutlinedButton.icon(
            key: const Key('creation-more'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget)),
            onPressed: more,
            icon: const Icon(Icons.visibility_outlined),
            label: Text(l10n.creationMore),
          ),
        ],
      ]),
    );
  }
}
