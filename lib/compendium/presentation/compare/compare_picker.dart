// COMPENDIO — CONFRONTO, scelta della seconda voce (29/12/2026, Parte 8): pop-up comune
// (AtlasPopup) con il campo di ricerca e l'elenco delle voci DELLO STESSO TIPO visibili a chi
// guarda (ospite: niente bozze), tranne la voce aperta. Toccata una voce si apre la pagina
// del confronto (/compendium/compare?a=…&b=…). Righe da 48 px; colori dal tema.
// Se l'elenco è troppo alto o basso: cambiare _listHeight.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_routes.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../core/widgets/icons/atlas_icon.dart';
import '../../../features/settings/presentation/widgets/settings_search_field.dart';
import '../../domain/compendium_browse.dart';
import '../../domain/compendium_entry.dart';
import '../../domain/search_index.dart';
import '../../providers/compendium_providers.dart';
import '../entry_icon.dart';

const double _listHeight = 320;

/// Apre la scelta della voce da confrontare con [entry].
Future<void> showComparePicker(BuildContext context, CompendiumEntry entry) =>
    showAtlasPopup<void>(context, (_) => _ComparePicker(entry: entry));

class _ComparePicker extends ConsumerStatefulWidget {
  const _ComparePicker({required this.entry});

  final CompendiumEntry entry;

  @override
  ConsumerState<_ComparePicker> createState() => _ComparePickerState();
}

class _ComparePickerState extends ConsumerState<_ComparePicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final q = normalize(_query);
    final same = [
      for (final e in ref.watch(visibleCompendiumProvider).value ?? const <CompendiumEntry>[])
        if (e.type == widget.entry.type && e.id != widget.entry.id && nameMatches(e, q)) e,
    ]..sort((a, b) => a.displayName(lang).compareTo(b.displayName(lang)));
    return AtlasPopup(
      iconAsset: AtlasIcons.setCompare,
      title: l10n.compCompareWith(widget.entry.displayName(lang)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        SettingsSearchField(
          key: const Key('compare-search'),
          padded: false,
          hintText: l10n.compCompareSearch,
          onChanged: (v) => setState(() => _query = v),
        ),
        SizedBox(
          height: _listHeight,
          child: same.isEmpty
              ? Center(child: Text(l10n.compEmptyFilters, textAlign: TextAlign.center))
              : ListView.builder(
                  itemCount: same.length,
                  itemBuilder: (context, i) => ListTile(
                    key: ValueKey('compare-pick-${same[i].id}'),
                    minTileHeight: AtlasLayout.minTouchTarget,
                    leading: EntryIcon(entry: same[i], size: 32),
                    title: Text(same[i].displayName(lang)),
                    onTap: () {
                      final router = GoRouter.of(context); // il pop-up si chiude prima di aprire
                      Navigator.of(context).pop();
                      router.push(AppRoutes.compendiumCompare(widget.entry.id, same[i].id));
                    },
                  ),
                ),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
      ],
    );
  }
}
