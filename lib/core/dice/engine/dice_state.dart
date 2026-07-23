enum DiceState {
  /// Dado fermo, pronto al lancio
  idle,
  /// Animazione di rotolamento
  rolling,
  /// Il dado ha terminato il movimento
  stopped,
  /// Pausa di suspense prima di mostrare il risultato
  suspense,
  /// Risultato normale
  normal,
  /// Critico naturale (max valore)
  critical,
  /// Fallimento naturale (min valore)
  failure,
  /// Il dado resta sul tavolo finché l'utente non tocca lo schermo
  waitingTap,
}