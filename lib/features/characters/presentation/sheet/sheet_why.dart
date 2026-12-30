// SCHEDA — le parole dei passaggi di un calcolo per "Perché questo numero?" (30/12/2026): stessi
// codici della creazione (ability, entry, base, proficiency, heavyArmor) più quelli della scheda.
// Il pop-up è why_popup.dart. Se manca il nome di un passaggio: è qui e in sheetWhyStep.
import 'package:flutter/widgets.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../rules/rules.dart';
import '../../domain/character.dart';
import '../../domain/character_scores.dart';
import '../../../creation/domain/creation_catalog.dart';
import '../why/why_popup.dart';

class SheetWhy {
  SheetWhy.of(this.context, this.character, this.catalog);

  final BuildContext context;
  final Character character;
  final CreationCatalog catalog;

  String _entry(String id) => catalog.byId[id]?.displayName(Localizations.localeOf(context).languageCode) ?? id;

  String label(ExplainStep s) {
    final l10n = context.l10n;
    return switch (s.code) {
      'ability' => l10n.creationWhyAbility(l10n.ruleAbilityName(s.detail!), finalAbilities(character.base)[Ast.byCode(s.detail)!]!),
      'entry' => _entry(s.detail!),
      'proficiency' => l10n.creationWhyProficiency(_entry(s.detail!)),
      'heavyArmor' => l10n.creationWhyHeavyArmor(_entry(s.detail!)),
      final code => l10n.sheetWhyStep(code),
    };
  }

  /// [show] scrive un numero (di base con il segno, tranne il primo se [plainFirst]).
  Future<void> open(String id, {required String name, required Explained<int> value, required String note, bool plainFirst = false, String Function(int)? show}) {
    String text(int v, bool plain) => show?.call(v) ?? (plain ? '$v' : signed(v));
    return showWhyPopup(
      context,
      key: Key('sheet-why-$id'),
      name: name,
      shown: text(value.value, plainFirst),
      formula: show == null && value.steps.length > 1 ? formula(value) : null,
      rows: [for (final (i, s) in value.steps.indexed) (label(s), text(s.value, plainFirst && i == 0))],
      note: note,
    );
  }
}
