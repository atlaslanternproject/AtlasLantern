// MOTORE DI BASE — controlli della scheda con le regole 2024 (08/12/2026).
// REGOLA: la scheda è del giocatore. Atlas NON cambia mai un valore: se le regole danno
// un risultato diverso restituisce un AVVISO ("secondo le regole 2024…") con il valore
// della scheda e quello delle regole; il DM e il giocatore hanno l'ultima parola.
// Due tipi:
// - suggestion: correzione sicura delle regole, da confermare (es. Percezione passiva);
// - choice: il giocatore ha scelto diversamente ("tieni come è ora"): solo promemoria.
// Verificato sull'SRD 5.2: Aumento dei punteggi (o talento) ai livelli di classe 4, 8,
// 12, 16 (19 = dono epico); sottoclasse al 3° livello di classe.
// Solo codici: le frasi sono nei file di traduzione.

enum NoticeKind { suggestion, choice }

class RuleNotice {
  const RuleNotice(this.code, this.kind, {this.sheet, this.rules});

  /// Codice stabile, es. 'passive_perception' (tradotto a schermo).
  final String code;
  final NoticeKind kind;

  /// Valore sulla scheda (resta questo) e valore secondo le regole.
  final Object? sheet;
  final Object? rules;
}

/// Livelli di classe con Aumento dei punteggi o talento.
const List<int> featLevels = [4, 8, 12, 16];

/// Livello di classe in cui si sceglie la sottoclasse (tutte le classi 2024).
const int subclassLevel = 3;

/// Valore della scheda diverso da quello calcolato.
RuleNotice? checkValue(
  String code, {
  required int sheet,
  required int rules,
  NoticeKind kind = NoticeKind.suggestion,
}) =>
    sheet == rules ? null : RuleNotice(code, kind, sheet: sheet, rules: rules);

/// Più incantesimi preparati del massimo della classe.
RuleNotice? checkPrepared(
  String code, {
  required int sheet,
  required int limit,
  NoticeKind kind = NoticeKind.choice,
}) => sheet > limit ? RuleNotice(code, kind, sheet: sheet, rules: limit) : null;

/// Talenti di classe mancanti (Aumento dei punteggi o talento ai livelli 4, 8…).
RuleNotice? checkClassFeats(
  String code, {
  required int classLevel,
  required int recorded,
  NoticeKind kind = NoticeKind.choice,
}) {
  final expected = featLevels.where((l) => classLevel >= l).length;
  return recorded < expected
      ? RuleNotice(code, kind, sheet: recorded, rules: expected)
      : null;
}

/// Sottoclasse scritta prima del 3° livello di quella classe.
RuleNotice? checkSubclass(
  String code, {
  required int classLevel,
  required bool hasSubclass,
}) => hasSubclass && classLevel < subclassLevel
    ? RuleNotice(
        code,
        NoticeKind.suggestion,
        sheet: classLevel,
        rules: subclassLevel,
      )
    : null;

/// Una scelta delle regole che sulla scheda manca (es. caratteristica degli incantesimi
/// della specie, strumenti del background, sintonia di un oggetto).
RuleNotice? checkPresent(
  String code, {
  required bool present,
  NoticeKind kind = NoticeKind.suggestion,
}) => present ? null : RuleNotice(code, kind);
