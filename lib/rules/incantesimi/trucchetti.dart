// INCANTESIMI — progressione dei trucchetti (spostata da bonuses.dart il 09/12/2026).
// DA RIVEDERE ALLA TAPPA 9: per ora nessun codice REG. I dadi crescono con il LIVELLO
// DEL PERSONAGGIO (5, 11, 17), anche in multiclasse; per Deflagrazione occulta sono i
// raggi. Esempio: livello 5 → 2 volte i dadi. Solo Dart puro.

/// Livelli del personaggio in cui i trucchetti migliorano.
const List<int> cantripUpgradeLevels = [5, 11, 17];

/// Quante volte il trucchetto tira i suoi dadi (o quanti raggi): 1, 2, 3 o 4.
int cantripScale(int characterLevel) =>
    1 + cantripUpgradeLevels.where((l) => characterLevel >= l).length;
