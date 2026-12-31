// SCHEDA — i numeri in testa (disegno "scheda", 30/12/2026): punti ferita massimi, CA, Iniziativa,
// Velocità, Competenza e le 6 caratteristiche in fila (la primaria della classe in oro). Il tocco
// apre "Perché questo numero?". Calcoli in domain/sheet/sheet_numbers.dart, qui solo disposizione e
// parole. "—" = manca qualcosa per calcolarlo (personaggio senza classe o specie).
import 'package:flutter/material.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../rules/rules.dart';
import '../../../domain/character.dart';
import '../../../domain/character_scores.dart';
import '../../../domain/numbers/character_numbers.dart';
import '../../../domain/sheet/sheet_casting.dart';
import '../../../domain/sheet/sheet_numbers.dart';
import '../../../domain/state/state_effects.dart';
import '../../../domain/worn_items.dart';
import '../sheet_colors.dart';
import '../sheet_tile.dart';
import '../sheet_why.dart';

/// Larghezza minima di CA, Iniziativa… con il testo normale (sotto: due per riga).
const double _numberMin = 64;

/// Con l'ispirazione sono cinque: un po' più stretti, così restano in una fila anche a 320 px.
const double _fiveMin = 50;

class NumbersSection {
  NumbersSection(this.context, this.character, this.why, {required this.feet, this.effects = const StateEffects.none(), this.inspiration}) : _numbers = sheetNumbers(character, why.catalog);

  final BuildContext context;
  final Character character;
  final SheetWhy why;

  /// Distanza nelle unità scelte (Torre > Lingua).
  final String Function(int feet) feet;
  final CharacterNumbers _numbers;

  /// Condizioni e Indebolimento (stato di gioco): cambiano la velocità mostrata.
  final StateEffects effects;

  /// Riquadro "Ispirazione" (stato di gioco); null = non c'è.
  final Widget? inspiration;

  /// Il giocatore ha detto che cosa indossa (worn_items.dart).
  bool get _chosen {
    final g = wornGear(character, (id) => why.catalog.byId[id]);
    return g.armorChosen || g.shieldChosen;
  }

  Widget _tile(String id, Explained<int>? value, {required bool wide, Widget? icon}) {
    final l10n = context.l10n;
    final speed = id == 'speed', sign = id == 'initiative';
    final now = speed && value != null ? effects.speed(value.value) : null, changed = now != null && now != value!.value;
    final shown = value == null ? '—' : (speed ? feet(now!) : (sign ? signedPlus(value.value) : '${value.value}'));
    return SheetTile(
      key: Key('sheet-number-$id'),
      value: shown,
      label: id == 'hp' ? l10n.sheetHpMax : (wide ? l10n.creationNumberName(id) : l10n.creationNumber(id)),
      spoken: '${l10n.creationNumberName(id)}: $shown',
      icon: wide || id == 'hp' ? icon : null,
      labelFirst: wide,
      large: id == 'hp',
      valueColor: changed ? context.atlas.warning : null,
      onTap: value == null
          ? null
          : () => why.open(id,
              name: l10n.creationNumberName(id), value: value, note: changed ? l10n.playSpeedNow(shown, feet(value.value)) : (id == 'ac' && _chosen ? l10n.sheetAcChosen : l10n.sheetNumberNote(id)), plainFirst: !sign, show: speed ? feet : null, roll: sign ? (D20TestKind.check, Ast.dex) : null),
    );
  }

  /// "Perché?" dei PF massimi, dal riquadro dello stato di gioco; null = non si possono calcolare.
  VoidCallback? get whyHitPoints => _numbers.hp == null
      ? null
      : () => why.open('hp', name: context.l10n.creationNumberName('hp'), value: _numbers.hp!, note: context.l10n.playHpNote, plainFirst: true);

  Widget get hitPoints => _tile('hp', _numbers.hp, wide: false, icon: const Icon(Icons.favorite_border));

  /// CA, Iniziativa, Velocità e Competenza; sul computer ([wide]) la Competenza sta sotto.
  Widget main({required bool wide}) {
    final l10n = context.l10n;
    final level = sheetLevel(character.base);
    final pb = level == null ? null : proficiencyBonus(level);
    final shown = pb == null ? '—' : signed(pb);
    final tiles = [
      _tile('ac', _numbers.ac, wide: wide, icon: const Icon(Icons.shield_outlined)),
      _tile('initiative', _numbers.initiative, wide: wide, icon: const Icon(Icons.bolt)),
      _tile('speed', _numbers.speed, wide: wide, icon: const Icon(Icons.arrow_upward)),
    ];
    final competence = SheetTile(
      key: const Key('sheet-number-pb'),
      value: shown,
      label: wide ? (inspiration == null ? l10n.sheetProficiency : l10n.sheetProficiencyWide) : l10n.sheetProficiencyShort,
      spoken: '${l10n.sheetProficiency}: $shown',
      gold: true,
      inline: wide,
      icon: wide ? const Icon(Icons.emoji_events_outlined) : null,
      onTap: pb == null
          ? null
          : () => why.open('pb', name: l10n.sheetProficiency, value: Explained(pb, [ExplainStep('levelBonus', pb, detail: '$level')]), note: l10n.sheetNumberNote('pb')),
    );
    if (!wide) return SheetTileRow(min: inspiration == null ? _numberMin : _fiveMin, children: [...tiles, competence, ?inspiration]);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [SheetTileRow(children: tiles), const SizedBox(height: AtlasSpacing.sm), if (inspiration == null) competence else SheetTileRow(children: [competence, inspiration!])]);
  }

  /// Le 6 caratteristiche: in una fila sul telefono, 3 × 2 sul computer.
  Widget abilities({required bool wide}) {
    final l10n = context.l10n;
    final scores = finalAbilities(character.base);
    final primary = _primary(scores);
    return SheetTileRow(
      key: const Key('character-abilities'),
      columns: wide ? 3 : null,
      children: [
        for (final a in Ast.values)
          () {
            // Come nei disegni il modificatore è azzurro.
            final mod = signedPlus(abilityModifier(scores[a]!)), blue = sheetReadable(context.atlas, context.atlas.primary), name = l10n.ruleAbilityName(a.code);
            return SheetTile(
              key: Key('sheet-ability-${a.code}'),
              value: wide ? '${scores[a]}' : mod,
              small: wide ? mod : '${scores[a]}',
              label: l10n.ruleAbilityAbbr(a.code),
              spoken: '$name: ${scores[a]}, $mod',
              labelFirst: true,
              valueColor: wide || primary.contains(a) ? null : blue,
              smallColor: wide ? blue : null,
              gold: primary.contains(a),
              onTap: () => why.open(
                'ability',
                name: name,
                value: abilityExplained(character.base, a),
                plainFirst: true,
                note: l10n.sheetAbilityNote(scores[a]!, mod),
                roll: (D20TestKind.check, a),
                rollBonus: abilityModifier(scores[a]!),
              ),
            );
          }(),
      ],
    );
  }

  /// Caratteristica primaria della prima classe; se la classe ne ammette due, la più alta.
  Set<Ast> _primary(Map<Ast, int> scores) {
    final data = why.catalog.entry(character.base.build.classes.firstOrNull?.id, 'class')?.data['primary'];
    List<Ast> of(String key) => [for (final x in ((data is Map ? data[key] : null) as List?) ?? const []) ?Ast.byCode('$x')];
    final any = of('any');
    return {...of('all'), if (any.isNotEmpty) any.reduce((a, b) => scores[b]! > scores[a]! ? b : a)};
  }
}
