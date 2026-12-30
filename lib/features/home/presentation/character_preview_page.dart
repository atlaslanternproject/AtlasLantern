// PROFILO SULLA MAPPA (tocco sul tondo in alto nella Home): il personaggio attivo con ritratto, nome,
// specie, classe e livello, punti ferita e CA, "Apri la scheda" e, se i personaggi sono più di uno, la
// scelta di quello attivo (31/12/2026; prima diceva "in arrivo"). Senza personaggi invita a crearne
// uno nella Taverna. Il ritratto si allarga dal tondo della Home (Hero); con "Riduci animazioni" la
// pagina compare in dissolvenza. Conti e parole sono quelli della scheda: qui niente regole.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_routes.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/brand/atlas_loader.dart';
import '../../../core/widgets/buttons/atlas_primary_button.dart';
import '../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../core/widgets/layout/atlas_page_list.dart';
import '../../characters/domain/character.dart';
import '../../characters/domain/sheet/sheet_numbers.dart';
import '../../characters/presentation/character_labels.dart';
import '../../characters/presentation/sheet/sheet_tile.dart';
import '../../characters/providers/character_providers.dart';
import '../../characters/providers/last_character_provider.dart';
import '../../characters/providers/sheet_providers.dart';
import 'active_avatar.dart';

/// Etichetta comune del ritratto che vola (Home → profilo).
const String characterPortraitHero = 'character-portrait';

/// Misura del ritratto nell'intestazione.
const double _portraitSize = 160;

void openCharacterPreview(BuildContext context, {required String? url, required String name}) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CharacterPreviewPage(url: url, name: name)));
}

class CharacterPreviewPage extends ConsumerWidget {
  const CharacterPreviewPage({super.key, required this.url, required this.name});

  final String? url;

  /// Nome utente: si vede finché non c'è un personaggio.
  final String name;

  /// Chiude il profilo e apre [route]: la freccia indietro riporta alla Mappa.
  void _open(BuildContext context, String route) {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    route == AppRoutes.characters ? router.go(route) : router.push(route);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.atlas;
    final l10n = context.l10n;
    final async = ref.watch(characterListProvider);
    final all = async.value?.characters ?? const <Character>[];
    final c = ref.watch(activeCharacterProvider);
    final who = c == null ? '' : characterWho(context, ref.watch(sheetCatalogProvider), c.base);
    final soft = AtlasText.body.copyWith(color: p.textSecondary);
    return AtlasFixedHeaderPage(
      compactOnPhone: true,
      title: l10n.homeProfileTitle,
      onBack: () => Navigator.of(context).pop(),
      body: AtlasPageList(children: [
        Center(child: Hero(tag: characterPortraitHero, child: ActiveAvatar(url: url, size: _portraitSize))),
        const SizedBox(height: AtlasSpacing.sm),
        Text(c?.base.name ?? name,
            key: const Key('profile-name'), textAlign: TextAlign.center, style: AtlasText.cardTitle.copyWith(color: p.textPrimary).withTitleFont(context)),
        if (who.isNotEmpty) Text(who, textAlign: TextAlign.center, style: soft),
        const SizedBox(height: AtlasSpacing.sm),
        if (c != null) ...[
          _numbers(context, ref, c),
          const SizedBox(height: AtlasSpacing.sm),
          AtlasPrimaryButton(key: const Key('profile-sheet'), text: l10n.homeOpenSheet, onPressed: () => _open(context, AppRoutes.character(c.id))),
          if (all.length > 1) ...[
            const SizedBox(height: AtlasSpacing.md),
            Semantics(header: true, child: Text(l10n.homeChooseActive, style: AtlasText.optionTitle.copyWith(color: p.textPrimary))),
            Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.xs, children: [
              for (final x in all)
                ChoiceChip(
                  key: Key('profile-choose-${x.id}'),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  label: Text(x.base.name),
                  selected: x.id == c.id,
                  onSelected: (_) => ref.read(lastCharacterProvider.notifier).opened(x.id),
                ),
            ]),
          ],
        ] else if (async.isLoading && !async.hasError)
          const Center(child: AtlasLoader())
        else if (async.value == null)
          AtlasErrorBox(message: l10n.characterLoadError)
        else ...[
          Text(l10n.homeCreateFirst, key: const Key('profile-empty'), textAlign: TextAlign.center, style: soft),
          const SizedBox(height: AtlasSpacing.md),
          AtlasPrimaryButton(key: const Key('profile-tavern'), text: l10n.homeGoTavern, onPressed: () => _open(context, AppRoutes.characters)),
        ],
      ]),
    );
  }

  /// Punti ferita massimi e CA come nella scheda; "—" = non si possono ancora calcolare.
  Widget _numbers(BuildContext context, WidgetRef ref, Character c) {
    final l10n = context.l10n;
    final numbers = ref.watch(sheetReadyProvider) ? sheetNumbers(c, ref.watch(sheetCatalogProvider)) : null;
    Widget tile(String id, String label, int? value, IconData icon) =>
        SheetTile(key: Key('profile-$id'), value: '${value ?? '—'}', label: label, spoken: '$label: ${value ?? '—'}', icon: Icon(icon), large: true);
    return SheetTileRow(children: [
      tile('hp', l10n.sheetHpMax, numbers?.hp?.value, Icons.favorite_border),
      tile('ac', l10n.creationNumberName('ac'), numbers?.ac?.value, Icons.shield_outlined),
    ]);
  }
}
