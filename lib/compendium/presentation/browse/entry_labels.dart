// COMPENDIO — scritte di una voce per carte, righe dell'elenco e carta aperta (Q11-3):
// nome nella lingua scelta, livello breve ("Trucchetto", "Liv. 3") e lungo, scuola,
// componenti ("V, S, M") e la frase per i lettori di schermo. UNICO punto: carta,
// riga e carta aperta usano queste, così dicono sempre la stessa cosa.
// Le voci che non sono incantesimi mostrano il tipo (es. "Abilità") o la categoria al
// posto del livello e, al posto della scuola, la sigla (FOR, DES… o mr, mo…: F1 09/12/2026).
// Oggetti (F4): rarità (se magici) o categoria al posto del livello, prezzo al posto della scuola.
// Strumenti, armi e armature (23/12/2026) come gli oggetti (isInventoryItem).
// Talenti (24/12/2026): la categoria del talento ("Talento Origini") al posto del livello.
// Sottoclassi (28/12/2026): "Sottoclasse · Warlock", la classe al posto della scuola.
// Mostri (29/12/2026): il tipo ("Bestia") al posto del livello, "GS 1/4" al posto della scuola.
// Fuori dall'SRD (30/12/2026): outsideSrd vale solo per la fonte privata; lo dice anche la frase.
import 'package:flutter/widgets.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../l10n/app_localizations.dart';
import '../../domain/class_keys.dart';
import '../../domain/compendium_category.dart';
import '../../domain/compendium_entry.dart';
import '../../domain/item_price.dart';
import '../../domain/monster.dart';
import '../item_facts.dart';

class EntryLabels {
  EntryLabels._(this._l10n, this.name, this.levelShort, this.levelLong, this.school, this.components, this.outsideSrd);

  factory EntryLabels.of(BuildContext context, CompendiumEntry e) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final d = e.data;
    final spell = e.type == 'spell';
    final level = (d['level'] as num?)?.toInt() ?? 0;
    final category = CompendiumCategory.of(e);
    final typed = CompendiumCategory.rules.types.contains(e.type) || e.type == 'subclass';
    final kind = typed
        ? l10n.compTypeName(e.type)
        : e.type == monsterType
            ? (monsterKind(e) == null ? l10n.compCategoryName('monsters') : l10n.monsterKindName(monsterKind(e)!))
        : e.type == 'feat'
            ? l10n.compFeatCategory('${d['category']}')
        : isInventoryItem(e)
            ? (d['rarity'] is String ? l10n.compItemRarity(d['rarity'] as String) : l10n.compItemCategory('${d['category']}'))
            : category == null
                ? ''
                : l10n.compCategoryName(category.name);
    final detail = switch (e.type) {
      'ability' => l10n.ruleAbilityAbbr(e.id),
      'skill' => l10n.ruleAbilityAbbr('${d['ability']}'),
      'coin' => l10n.ruleCoinAbbr(e.id),
      'rule' => e.id,
      // Mostri (29/12/2026): il grado di sfida ("GS 1/4").
      monsterType => '${l10n.monsterCrShort} ${d['gs'] ?? '—'}',
      'subclass' => classKeysOf(e).map(l10n.compClassName).join(', '),
      'item' || 'tool' || 'weapon' || 'armor' => d['priceCp'] is num ? itemPriceText(l10n, (d['priceCp'] as num).toInt(), lang) : '',
      _ => d['school'] is String ? l10n.compSchoolName(d['school'] as String) : '',
    };
    return EntryLabels._(
      l10n,
      e.displayName(lang),
      !spell ? kind : (level == 0 ? l10n.compCantrip : l10n.compLevelShort(level)),
      !spell ? kind : (level == 0 ? l10n.compCantrip : '${l10n.compLevel} $level'),
      detail,
      ((d['components'] as List?) ?? const []).map((c) => '$c'.toUpperCase()).join(', '),
      e.source == EntrySource.privato,
    );
  }

  final AppLocalizations _l10n;
  final String name;
  final String levelShort;
  final String levelLong;
  final String school;
  final String components;

  /// Voce del pacchetto privato: segno "Fuori dall'SRD" (AtlasNewBadge.outsideSrd).
  final bool outsideSrd;

  /// Riga sotto il nome nell'elenco: "Liv. 3 · Invocazione".
  String get subtitle => school.isEmpty ? levelShort : '$levelShort · $school';

  /// Frase per i lettori di schermo.
  String spoken({required bool favorite, required bool isNew}) => [
    name,
    levelLong,
    if (school.isNotEmpty) school,
    if (outsideSrd) _l10n.compOutsideSrd,
    if (favorite) _l10n.compFavoriteOn,
    if (isNew) _l10n.compNew,
  ].join(', ');
}
