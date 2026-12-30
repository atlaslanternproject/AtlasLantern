// FORMATI — misure DENTRO i testi del compendio (29/12/2026, Parte 7): i testi italiani sono in
// metri e chili; con Torre > Lingua su piedi o libbre si convertono SOLO quando si mostrano
// (i testi salvati non cambiano). Convenzione dei manuali italiani (atlas_formats.dart):
// 1,5 m = 5 piedi, 1,5 km = 1 miglio, 2,5 cm = 1 pollice, 30 cm = 1 piede, 0,5 kg = 1 libbra.
// Forme (prompt_pezzi, punto 6; un test ciascuna in test/core/text_units_test.dart):
// metri con virgola, coppie "18/36 metri", "10 × 3 metri" (solo la misura), "1d10 × 3 metri",
// "lunga 9 metri e larga 1,5" (numero senza unità dopo un altro), aree ("metri quadrati"),
// chilometri, centimetri ("60 × 60 cm", "120-210 centimetri", "90 x 60 x 60 centimetri"), chili. Litri e grammi no.
// Le voci in [noAutoConvert] restano in metri (il numero cambia significato).
// Solo Dart puro. Se una forma non si converte: guardare le espressioni qui sotto.
import 'atlas_formats.dart';

/// Parole delle unità nella lingua del testo (dai file di traduzione).
class UnitWords {
  const UnitWords({required this.foot, required this.feet, required this.mile, required this.miles,
      required this.inch, required this.inches, required this.pound, required this.pounds,
      required this.squareFeet, required this.squareSide, required this.range});

  final String foot, feet, mile, miles, inch, inches, pound, pounds;

  /// "{n} piedi quadrati"; "un quadrato di {n} piedi di lato"; "da {a} a {b}".
  final String Function(String n) squareFeet, squareSide;
  final String Function(String a, String b) range;
}

/// Voci da non convertire in automatico (prompt_pezzi, punto 6).
const Set<String> noAutoConvert = {'SPL244', 'SPL306', 'CND007', 'WPP006', 'SCL043', 'SCL047', 'SPL139', 'SPL293'};

const _n = r'(\d{1,3}(?:\.\d{3})+|\d+(?:,\d+)?)';
double _v(String s) => double.parse(s.replaceAll('.', '').replaceAll(',', '.'));

String convertTextUnits(String text, UnitWords w, {required bool feet, required bool pounds, String locale = 'it'}) {
  String num(double x) => formatNumber(((x * 2).round() / 2), locale: locale);
  String ft(double m) => num(m / metersPerFoot);
  String feetWord(String n) => n == '1' ? w.foot : w.feet;
  var s = text;
  if (feet) {
    // Aree: lato fino a 3 m = quadrato di quel lato; oltre = area vera.
    s = s.replaceAllMapped(RegExp('$_n metri quadrati'), (m) {
      final v = _v(m[1]!);
      return v <= 3 ? w.squareSide(ft(v)) : w.squareFeet(formatNumber((v / (metersPerFoot * metersPerFoot)).roundToDouble(), locale: locale));
    });
    // Centimetri: intervallo, A × B, singolo (sotto i 30 cm in pollici).
    String cm(double v) => v < 30 ? num(v / 2.5) : num(v / 30);
    String cmWord(double v, String n) => v < 30 ? (n == '1' ? w.inch : w.inches) : feetWord(n);
    s = s.replaceAllMapped(RegExp('$_n-$_n (?:centimetri|cm)\\b'), (m) {
      final b = _v(m[2]!);
      return '${w.range(cm(_v(m[1]!)), cm(b))} ${cmWord(b, cm(b))}';
    });
    // 30/12/2026: tre misure "90 x 60 x 60 centimetri" (Scrigno segreto), con x o ×.
    s = s.replaceAllMapped(RegExp('$_n [x×] $_n [x×] $_n (?:centimetri|cm)\\b'), (m) {
      final c = _v(m[3]!);
      return '${cm(_v(m[1]!))} × ${cm(_v(m[2]!))} × ${cm(c)} ${cmWord(c, cm(c))}';
    });
    s = s.replaceAllMapped(RegExp('$_n × $_n (?:centimetri|cm)\\b'), (m) {
      final b = _v(m[2]!);
      return '${cm(_v(m[1]!))} × ${cm(b)} ${cmWord(b, cm(b))}';
    });
    s = s.replaceAllMapped(RegExp('$_n (?:centimetri|centimetro|cm)\\b'), (m) {
      final v = _v(m[1]!);
      return '${cm(v)} ${cmWord(v, cm(v))}';
    });
    // Chilometri → miglia.
    s = s.replaceAllMapped(RegExp('$_n (?:chilometri|chilometro|km)\\b'), (m) {
      final n = num(_v(m[1]!) / kilometersPerMile);
      return '$n ${n == '1' ? w.mile : w.miles}';
    });
    // Coppie "18/36 metri".
    s = s.replaceAllMapped(RegExp('$_n/$_n (?:metri|m)\\b'), (m) => '${ft(_v(m[1]!))}/${ft(_v(m[2]!))} ${w.feet}');
    // Metri, poi un numero senza unità dopo "e larga/alta/profonda/lunga/spessa".
    s = s.replaceAllMapped(
      RegExp('$_n (?:metri|metro|m)\\b((?:[^.;\\d]{0,30}?) e (?:larg|alt|profond|lung|spess)[aoie] )$_n(?![\\d,]| ?(?:metri|m\\b|cm|centimetri))'),
      (m) => '${ft(_v(m[1]!))} ${feetWord(ft(_v(m[1]!)))}${m[2]}${ft(_v(m[3]!))}',
    );
    s = s.replaceAllMapped(RegExp('$_n (?:metri|metro|m)\\b'), (m) => '${ft(_v(m[1]!))} ${feetWord(ft(_v(m[1]!)))}');
  }
  if (pounds) {
    s = s.replaceAllMapped(RegExp('$_n (?:chilogrammi|chilogrammo|chili|chilo|kg)\\b'), (m) {
      final n = num(_v(m[1]!) / kilogramsPerPound);
      return '$n ${n == '1' ? w.pound : w.pounds}';
    });
  }
  return s;
}
