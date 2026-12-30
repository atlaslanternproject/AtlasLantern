// Misure dentro i testi (29/12/2026, Parte 7): una prova per ogni forma di prompt_pezzi, punto 6.
import 'package:atlaslantern_flutter/core/format/text_units.dart';
import 'package:flutter_test/flutter_test.dart';

final _w = UnitWords(
  foot: 'piede', feet: 'piedi', mile: 'miglio', miles: 'miglia', inch: 'pollice', inches: 'pollici',
  pound: 'libbra', pounds: 'libbre', squareFeet: (n) => '$n piedi quadrati', squareSide: (n) => 'un quadrato di $n piedi di lato',
  range: (a, b) => 'da $a a $b',
);
String _c(String s, {bool feet = true, bool pounds = true}) => convertTextUnits(s, _w, feet: feet, pounds: pounds);

void main() {
  test('metri con virgola', () {
    expect(_c('alto 1,2 m, poi 1,8 m e 2,4 m'), 'alto 4 piedi, poi 6 piedi e 8 piedi');
    expect(_c('entro 9 metri'), 'entro 30 piedi');
    expect(_c('a 1,5 metri'), 'a 5 piedi');
  });
  test('coppia', () => expect(_c('gittata 18/36 metri'), 'gittata 60/120 piedi'));
  test('moltiplicazione: solo la misura', () => expect(_c('10 × 3 metri'), '10 × 10 piedi'));
  test('dado per misura', () => expect(_c('profonda 1d10 × 3 metri'), 'profonda 1d10 × 10 piedi'));
  test('numero senza unità dopo un altro', () => expect(_c('lunga 9 metri e larga 1,5.'), 'lunga 30 piedi e larga 5.'));
  test('aree', () {
    expect(_c('occupa 1,5 metri quadrati'), 'occupa un quadrato di 5 piedi di lato');
    expect(_c('occupa 3 metri quadrati'), 'occupa un quadrato di 10 piedi di lato');
    expect(_c('fino a 225 metri quadrati'), 'fino a 2.500 piedi quadrati');
  });
  test('chilometri', () => expect(_c('per 1,5 km'), 'per 1 miglio'));
  test('centimetri', () {
    expect(_c('2,5 cm'), '1 pollice');
    expect(_c('30 cm'), '1 piede');
    expect(_c('60 × 60 cm'), '2 × 2 piedi');
    expect(_c('uno scrigno che misura 90 x 60 x 60 centimetri'), 'uno scrigno che misura 3 × 2 × 2 piedi');
    expect(_c('alti 120-210 centimetri'), 'alti da 4 a 7 piedi');
  });
  test('peso', () {
    expect(_c('pesa 0,5 kg'), 'pesa 1 libbra');
    expect(_c('pesa 2 chili, poi 10 chilogrammi'), 'pesa 4 libbre, poi 20 libbre');
  });
  test('litri, grammi e "in piedi" restano; metri se non si chiede', () {
    expect(_c('2 litri e 5 grammi, resta in piedi'), '2 litri e 5 grammi, resta in piedi');
    expect(_c('entro 9 metri', feet: false), 'entro 9 metri');
    expect(_c('pesa 2 kg', pounds: false), 'pesa 2 kg');
  });
}
