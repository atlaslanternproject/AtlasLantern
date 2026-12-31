// MOTORE DI BASE — passaggi spiegati, comuni a tutti i calcoli (08/12/2026).
// Ogni calcolo restituisce il valore + i passaggi che lo hanno prodotto, così la
// schermata dei risultati è sempre uguale ("14 + 5 = 19 contro CD 15: successo").
// Solo Dart puro: niente widget, niente Firebase, niente frasi (solo codici; le
// parole stanno nei file di traduzione).

/// Un passaggio di un calcolo (es. "dado 14", "modificatore +5").
class ExplainStep {
  const ExplainStep(this.code, this.value, {this.detail});

  /// Codice del passaggio, tradotto a schermo: 'die.d20', 'mod.ability', 'prof',
  /// 'bonus', 'exhaustion'… (se a schermo manca una traduzione: aggiungerla qui e
  /// nei file .arb).
  final String code;

  /// Contributo numerico (può essere negativo).
  final int value;

  /// Informazione in più facoltativa (es. 'str' per la caratteristica usata).
  final String? detail;
}

/// Risultato di un calcolo: valore finale + passaggi.
class Explained<T> {
  const Explained(this.value, this.steps);

  final T value;
  final List<ExplainStep> steps;

  /// Somma dei passaggi (per i calcoli che sono solo somme).
  static Explained<int> sum(List<ExplainStep> steps) =>
      Explained(steps.fold<int>(0, (a, s) => a + s.value), List.unmodifiable(steps));
}

/// Segno tipografico di un numero: "+5", "−3" (meno vero), "0".
String signed(int value) =>
    value == 0 ? '0' : value > 0 ? '+$value' : '−${value.abs()}';

/// Come [signed], ma con "+0": per i modificatori scritti da soli (disegni della scheda).
String signedPlus(int value) => value == 0 ? '+0' : signed(value);

/// Formula leggibile, uguale in tutte le lingue: "14 + 5 − 2 = 17".
/// Il primo passaggio è il dado; gli zeri non si mostrano.
String formula(Explained<int> e) {
  final parts = e.steps.where((s) => s.value != 0).toList();
  if (parts.isEmpty) return '${e.value}';
  final buf = StringBuffer('${parts.first.value}');
  for (final s in parts.skip(1)) {
    buf.write(s.value > 0 ? ' + ${s.value}' : ' − ${s.value.abs()}');
  }
  if (parts.length > 1) buf.write(' = ${e.value}');
  return buf.toString();
}
