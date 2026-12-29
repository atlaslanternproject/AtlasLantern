// COMPENDIO — dati di regola di una voce, come righe "etichetta: valore"
// (08/12/2026). Incantesimi: livello, scuola, classi, tempo di lancio, gittata (in
// metri o piedi da AtlasFormats), componenti, durata, concentrazione, rituale.
// Condizioni: codici degli effetti (per ora visibili solo in modalità sviluppatore).
// Fondamenta (F1, 09/12/2026): sigla della caratteristica, caratteristica di un'abilità,
// valore di una moneta in monete di rame. Regole REG (F2): fonte, cartella, test collegato.
// Oggetti (F4): item_facts.dart. Strumenti, armi, armature (23/12/2026): equipment_facts.dart;
// [nameOf] dà i nomi delle voci collegate (proprietà, munizioni…). Dotazioni e lingue
// (24/12/2026): pack_language_facts.dart. Talenti e background (24/12/2026): feat_background_facts.dart.
// Specie (24/12/2026): species_facts.dart. Classi e sottoclassi (24/12/2026): class_facts.dart, subclass_facts.dart.
// Valori ancora in inglese nei dati (es. durata "1 minute"): si traducono quando si
// scrivono i testi italiani.
import 'package:flutter/material.dart';
import '../../features/settings/provider/regional_provider.dart';
import '../../l10n/app_localizations.dart';
import '../domain/compendium_entry.dart';
import '../domain/item_price.dart';
import 'class_facts.dart';
import 'equipment_facts.dart';
import 'feat_background_facts.dart';
import 'item_facts.dart';
import 'pack_language_facts.dart';
import 'plane_facts.dart';
import 'species_facts.dart';
import 'subclass_facts.dart';

export 'equipment_facts.dart' show EntryName;

/// Righe (etichetta, valore) dei dati di una voce.
List<(String, String)> entryFacts(AppLocalizations l10n, CompendiumEntry e, AtlasFormats formats,
    {EntryName? nameOf}) {
  final names = nameOf ?? (_) => null;
  final d = e.data;
  if (e.type == 'condition') {
    return [(l10n.compEffects, ((d['effects'] as List?) ?? const []).join(', '))];
  }
  switch (e.type) {
    case 'ability':
      return [(l10n.compAbbr, l10n.ruleAbilityAbbr(e.id))];
    case 'skill':
      final a = '${d['ability']}';
      return [(l10n.compTypeName('ability'), '${l10n.ruleAbilityName(a)} (${l10n.ruleAbilityAbbr(a)})')];
    case 'rule':
      return [
        (l10n.compRuleSource, l10n.compRuleSourcePage((d['page'] as num?)?.toInt() ?? 0)),
        (l10n.compRuleFolder, '${d['folder']}'),
        if (d['calc'] == false)
          (l10n.compRuleTextOnly, '${(d['reason'] as Map?)?[l10n.localeName] ?? (d['reason'] as Map?)?['en'] ?? ''}')
        else
          (l10n.compRuleTest, '${d['test']}'),
      ];
    case 'item':
      return isPack(e) ? packFacts(l10n, e, formats, names) : itemFacts(l10n, e, formats);
    case 'language':
      return languageFacts(l10n, e);
    case 'feat':
      return featFacts(l10n, e);
    case 'background':
      return backgroundFacts(l10n, e, formats.locale, names);
    case 'class':
      return classFacts(l10n, e, formats.locale, names);
    case 'subclass':
      return subclassFacts(l10n, e, formats.locale, names);
    case 'species':
      return speciesFacts(l10n, e, formats, names);
    case 'tool':
      return toolFacts(l10n, e, formats, names);
    case 'weapon':
      return weaponFacts(l10n, e, formats, names);
    case 'armor':
      return armorFacts(l10n, e, formats);
    // Tabelle dell'equipaggiamento (29/12/2026): i prezzi stanno nei campi, la tabella nel testo.
    case 'equipment_table':
      return [(l10n.compItemCategoryLabel, l10n.compTypeName(e.type))];
    // Piani del Multiverso (29/12/2026, solo pacchetto privato): plane_facts.dart.
    case 'plane':
      return planeFacts(l10n, e, names);
    case 'coin':
      return [(l10n.compCoinValue, '${d['valueCp']} ${l10n.ruleCoinAbbr('MON001')}')];
  }
  if (e.type != 'spell') return const [];
  final level = d['level'] as int? ?? 0;
  final range = (d['range'] as Map?) ?? const {};
  final rangeText = switch (range['kind']) {
    'self' => l10n.compRangeSelf,
    'touch' => l10n.compRangeTouch,
    'special' => l10n.compRangeSpecial,
    _ => range['feet'] is int ? formats.length((range['feet'] as int).toDouble()) : '—',
  };
  final cast = switch (d['castingTime']) {
    'action' => l10n.compActionAction,
    'bonusAction' => l10n.compActionBonus,
    'reaction' => l10n.compActionReaction,
    final other => '$other',
  };
  // 29/12/2026 (pacchetto privato): intestazione e materiali già in italiano (headerIt, materialIt,
  // castingTriggerIt) quando la voce li ha; altrimenti i campi di sempre.
  final it = l10n.localeName == 'it';
  final header = it ? (d['headerIt'] as Map?) : null;
  final trigger = (it ? d['castingTriggerIt'] : null) ?? d['castingTrigger'];
  final comps = ((d['components'] as List?) ?? const []).map((c) => '$c'.toUpperCase()).join(', ');
  final material = (it ? d['materialIt'] : null) ?? d['material'];
  return [
    (l10n.compLevel, level == 0 ? l10n.compCantrip : '$level'),
    (l10n.compSchool, l10n.compSchoolName('${d['school']}')),
    (l10n.compClasses, ((d['classes'] as List?) ?? const []).map((c) => l10n.compClassName('$c')).join(', ')),
    (l10n.compCastingTime, '${header?['castingTime'] ?? (trigger == null ? cast : '$cast, $trigger')}'),
    (l10n.compRange, '${header?['range'] ?? rangeText}'),
    (l10n.compComponents, material == null ? comps : '$comps ($material)'),
    (l10n.compDuration, '${header?['duration'] ?? d['duration']}'),
    (l10n.compConcentration, d['concentration'] == true ? l10n.compYes : l10n.compNo),
    (l10n.compRitual, d['ritual'] == true ? l10n.compYes : l10n.compNo),
  ];
}

/// Testo con **grassetto** (formato delle sorgenti SRD) come spazi di testo.
List<TextSpan> boldSpans(String text, TextStyle bold) {
  final parts = text.split('**');
  return [
    for (var i = 0; i < parts.length; i++)
      if (parts[i].isNotEmpty) TextSpan(text: parts[i], style: i.isOdd ? bold : null),
  ];
}
