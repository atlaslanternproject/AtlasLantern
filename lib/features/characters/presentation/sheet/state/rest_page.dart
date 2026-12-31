// SCHEDA, STATO DI GIOCO — la pagina RIPOSO (disegni "riposo-breve" e "riposo-lungo", 31/12/2026): che cosa
// torna, i Dadi Vita da tirare (solo nel breve, REG021), la razione facoltativa e "Inizia riposo".
// Alla fine si torna alla scheda, dove c'è "Annulla". A 0 punti ferita non si può riposare (SRD).
// Il conto è uno solo, restPlan (domain/state/state_rest.dart). Il riquadro del compagno arriva con
// i compagni.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../../app/app_routes.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../core/widgets/brand/atlas_loader.dart';
import '../../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../../../core/widgets/layout/atlas_page_list.dart';
import '../../../domain/character.dart';
import '../../../domain/inventory_uses.dart';
import '../../../domain/state/sheet_state.dart';
import '../../../domain/state/state_rest.dart';
import '../../../providers/character_providers.dart';
import '../../../providers/game_state_provider.dart';
import '../../../providers/sheet_providers.dart';
import '../sheet_card.dart';
import '../sheet_segments.dart';
import 'play_change.dart';
import 'rest_dice.dart';
import 'rest_list.dart';

/// Razioni (OBJ075).
const String _rations = 'OBJ075';

class RestPage extends ConsumerStatefulWidget {
  const RestPage({super.key, required this.characterId, required this.long});

  final String characterId;
  final bool long;

  @override
  ConsumerState<RestPage> createState() => _RestPageState();
}

class _RestPageState extends ConsumerState<RestPage> {
  late bool _long = widget.long;
  bool _eat = false;

  void _leave() => context.canPop() ? context.pop() : context.go(AppRoutes.character(widget.characterId));

  String? _ration(Character c) => c.play.items.entries.where((e) => e.value.ref == _rations && e.value.quantity > 0).firstOrNull?.key;

  void _start() {
    final l10n = context.l10n, catalog = ref.read(sheetCatalogProvider), lookup = ref.read(catalogLookupProvider);
    playChange(ref, widget.characterId, _long ? l10n.restLong : l10n.restShort, (c, _) {
      final after = restPlan(c, catalog, lookup, long: _long).after, ration = _long && _eat ? _ration(c) : null;
      return ration == null ? after : consumeOne(after, ration);
    });
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n, p = context.atlas, listing = ref.watch(characterListProvider).value, c = listing?.byId(widget.characterId);
    final List<Widget> children;
    if (listing == null || !ref.watch(sheetReadyProvider)) {
      children = const [Center(child: AtlasLoader())];
    } else if (c == null || !listing.canEdit(c.id) || !ref.watch(gameStateProvider)) {
      children = [AtlasErrorBox(message: c == null ? l10n.characterNotFound : l10n.characterNewerVersion, info: true)];
    } else {
      final catalog = ref.watch(sheetCatalogProvider), view = sheetState(c, catalog);
      final plan = restPlan(c, catalog, ref.watch(catalogLookupProvider), long: _long), ready = !view.down && !view.dead;
      children = [
        SheetSegments(
          keyPrefix: 'rest-kind',
          options: [('short', l10n.restShort), ('long', l10n.restLong)],
          selected: _long ? 'long' : 'short',
          onChanged: (v) => setState(() => _long = v == 'long'),
        ),
        if (!ready) AtlasErrorBox(key: const Key('rest-down'), message: l10n.playRestDown, info: true),
        RestList(before: c, view: view, plan: plan, long: _long),
        if (!_long) RestDiceCard(character: c, view: view, enabled: ready),
        if (_long && _ration(c) != null)
          SheetCard(
            child: CheckboxListTile(
              key: const Key('rest-ration'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(l10n.playRation, style: AtlasText.body.copyWith(color: p.textPrimary)),
              subtitle: Text(l10n.playOptional, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
              value: _eat,
              onChanged: (v) => setState(() => _eat = v!),
            ),
          ),
        FilledButton(
          key: const Key('rest-start'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget), backgroundColor: p.gold, foregroundColor: p.readableOn(p.gold)),
          onPressed: ready ? _start : null,
          child: Text(l10n.playRestStart(_long ? 'long' : 'short')),
        ),
        Text(l10n.playRestNote(_long ? 'long' : 'short'), style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
      ];
    }
    return AtlasFixedHeaderPage(
      title: l10n.playRestTitle,
      subtitle: c?.base.name,
      compactOnPhone: true,
      onBack: _leave,
      body: AtlasPageList(children: [for (final (i, w) in children.indexed) ...[if (i > 0) const SizedBox(height: AtlasSpacing.sm2), w]]),
    );
  }
}
