// SCHEDA — le parole dei passaggi di un calcolo per "Perché questo numero?" (30/12/2026): stessi
// codici della creazione (ability, entry, base, proficiency, heavyArmor) più quelli della scheda.
// Il pop-up è why_popup.dart. Se manca il nome di un passaggio: è qui e in sheetWhyStep.
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../rules/rules.dart';
import '../../domain/character.dart';
import '../../domain/character_scores.dart';
import '../../domain/sheet/sheet_build.dart';
import '../../../creation/domain/creation_catalog.dart';
import '../../domain/state/state_effects.dart';
import '../why/why_popup.dart';
import 'overview/check_roll.dart';

class SheetWhy {
  SheetWhy.of(this.context, this.character, this.catalog, {this.ref, this.effects = const StateEffects.none()});

  final BuildContext context;
  final Character character;
  final CreationCatalog catalog;

  /// Serve per "Tira"; null = solo spiegazione.
  final WidgetRef? ref;

  /// Condizioni e Indebolimento, contati nel tiro.
  final StateEffects effects;

  String _entry(String id) => catalog.byId[id]?.displayName(Localizations.localeOf(context).languageCode) ?? id;

  /// Nome di un privilegio di classe o sottoclasse dal suo codice.
  String _feature(String code) {
    final lang = Localizations.localeOf(context).languageCode;
    for (final c in sheetClasses(character.base, catalog)) {
      for (final f in [...c.features, ...c.subclassFeatures]) {
        if (f.code == code) return f.name[lang] ?? f.name['it'] ?? code;
      }
    }
    return code;
  }

  String label(ExplainStep s) {
    final l10n = context.l10n;
    return switch (s.code) {
      'ability' => l10n.creationWhyAbility(l10n.ruleAbilityName(s.detail!), finalAbilities(character.base)[Ast.byCode(s.detail)!]!),
      'entry' => _entry(s.detail!),
      'proficiency' => l10n.creationWhyProficiency(_entry(s.detail!)),
      'heavyArmor' => l10n.creationWhyHeavyArmor(_entry(s.detail!)),
      'abilityLevels' => l10n.sheetWhyAbilityLevels(l10n.ruleAbilityName(s.detail!), finalAbilities(character.base)[Ast.byCode(s.detail)!]!, character.base.build.level),
      'feature' => _feature(s.detail!),
      'levelBonus' => l10n.sheetWhyLevel(s.detail!),
      final code => l10n.sheetWhyStep(code),
    };
  }

  /// [roll] = che prova è: compare "Tira", con [rollBonus] se il bonus non è il numero spiegato.
  /// [show] scrive un numero (di base con il segno, tranne il primo se [plainFirst]).
  Future<void> open(String id, {required String name, required Explained<int> value, required String note, bool plainFirst = false, String Function(int)? show, (D20TestKind, Ast)? roll, int? rollBonus}) async {
    String text(int v, bool plain) => show?.call(v) ?? (plain ? '$v' : signed(v));
    final r = ref;
    final go = await showWhyPopup(
      context,
      key: Key('sheet-why-$id'),
      name: name,
      shown: text(value.value, plainFirst),
      formula: show == null && value.steps.length > 1 ? formula(value) : null,
      rows: [for (final (i, s) in value.steps.indexed) (label(s), text(s.value, plainFirst && i == 0))],
      note: note,
      canRoll: roll != null && r != null,
    );
    if (go && context.mounted) await rollCheck(context, r!, name: name, bonus: rollBonus ?? value.value, kind: roll!.$1, ability: roll.$2, effects: effects);
  }
}
