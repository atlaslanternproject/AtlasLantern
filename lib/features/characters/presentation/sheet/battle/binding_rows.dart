// SCHEDA, BATTAGLIA — a che cosa è legata una supplica (31/12/2026): l'arma del patto e il trucchetto di
// Deflagrazione agonizzante, Lancia occulta e Deflagrazione respingente. Si sceglie da un pop-up e si
// può cambiare: decide il giocatore. Calcoli e salvataggio in domain/sheet/battle_traits.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../creation/domain/creation_catalog.dart';
import '../../../domain/character.dart';
import '../../../domain/sheet/battle_traits.dart';
import '../../../domain/sheet/sheet_attacks.dart';
import '../../../providers/character_actions.dart';
import '../features/sheet_feature_row.dart' show localName;

class BindingRows extends ConsumerWidget {
  const BindingRows({super.key, required this.character, required this.catalog});

  final Character character;
  final CreationCatalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n, lang = Localizations.localeOf(context).languageCode;
    String name(BattleBinding b, String x) => catalog.byId[b.weapon ? character.play.items[x]?.ref : x]?.displayName(lang) ?? x;

    Future<void> choose(BattleBinding b) async {
      final picked = await showAtlasPopup<String>(
        context,
        (c) => AtlasPopup(title: localName(b.name, lang), message: l10n.attackBindAsk(b.weapon ? 'weapon' : 'cantrip'), actions: [
          for (final x in b.from) AtlasPopupButton(key: Key('attack-bind-$x'), text: name(b, x), onPressed: () => Navigator.pop(c, x)),
          TextButton(key: const Key('attack-bind-none'), onPressed: () => Navigator.pop(c, ''), child: Text(l10n.attackBindNone)),
        ]),
      );
      if (picked == null) return;
      ref.read(characterActionsProvider).update(character, setBinding(character, b, [if (picked.isNotEmpty) picked]));
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final b in battleTraits(character, catalog).bindings)
        if (b.weapon || b.from.length > 1)
          TextButton(
            key: Key('attack-binding-${b.code}'),
            style: TextButton.styleFrom(minimumSize: const Size(0, AtlasLayout.minTouchTarget), padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
            onPressed: () => choose(b),
            child: Text(l10n.attackBinding(localName(b.name, lang), b.picks.isEmpty ? l10n.attackBindMissing : b.picks.map((x) => name(b, x)).join(', '))),
          ),
    ]);
  }
}
