// PERSONAGGI — la borsa delle monete (F5.1, 22/12/2026).
// - Aggiungere o togliere monete di un tipo (mai sotto 0).
// - "Cambia in MO" (REG029): tutto in monete d'oro, il resto in argento e rame; il valore
//   totale non cambia mai.
// - Interruttore del peso delle monete (REG030), spento all'inizio.
// Ogni azione dà un personaggio nuovo ("Annulla" = quello di prima). Solo Dart puro.
import '../../../rules/rules.dart';
import 'character.dart';
import 'character_limits.dart';

/// Aggiunge [delta] monete di tipo [coin] (negativo = toglie).
Character addCoins(Character c, Coin coin, int delta) {
  final next = c.play.coins(coin) + delta;
  if (next < 0) throw StateError('non bastano: ${c.play.coins(coin)} ${coin.code}');
  if (next > maxCoinsPerType) throw StateError('troppe monete: $next');
  return _withPurse(c, {...c.play.purse, coin: next});
}

/// "Cambia in MO" (REG029).
Character exchangePurseToGold(Character c) => _withPurse(c, exchangeToGold(c.play.purse));

/// Accende o spegne il peso delle monete nel carico (REG030).
Character setCountCoinWeight(Character c, bool on) =>
    c.copyWith(play: c.play.copyWith(countCoinWeight: on));

// Le monete a 0 non si salvano (documento più piccolo).
Character _withPurse(Character c, Map<Coin, int> purse) => c.copyWith(
      play: c.play.copyWith(purse: Map.unmodifiable({
        for (final e in purse.entries)
          if (e.value > 0) e.key: e.value,
      })),
    );
