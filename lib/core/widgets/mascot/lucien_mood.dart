// Le 15 espressioni di Lucien, la mascotte (Q11-2, 08/12/2026).
// Ogni espressione ha la sua immagine in assets/mascot/ (512 px, WebP, fondo
// trasparente) e un effetto disegnato sopra (mascot_effects.dart).
// Le immagini sono state generate con AI e sono del proprietario: per una
// pubblicazione futura serviranno immagini con diritti chiari (QUESTIONARIO-11).
// L'immagine "occhi chiusi" della cartella risorse è solo un riferimento: non è qui.
// Per aggiungere un'espressione: immagine lucien_<nome>.webp + una riga qui sotto.

/// Effetti disegnati sopra Lucien (come nel mockup LucienVettoriale).
enum MascotEffect { none, spark, bang, quest, dots, scrib, drop, aura }

enum LucienMood {
  saluta(MascotEffect.none),
  neutro(MascotEffect.none),
  ghigno(MascotEffect.spark),
  compiaciuto(MascotEffect.spark),
  ride(MascotEffect.spark),
  sorpreso(MascotEffect.bang),
  sbalordito(MascotEffect.bang),
  pensieroso(MascotEffect.quest),
  annoiato(MascotEffect.dots),
  scocciato(MascotEffect.scrib),
  imbarazzato(MascotEffect.drop),
  sereno(MascotEffect.none),
  magia(MascotEffect.aura),
  grimorio(MascotEffect.aura),
  indica(MascotEffect.none);

  const LucienMood(this.effect);

  final MascotEffect effect;

  /// Percorso dell'immagine (nome stabile, non tradotto).
  String get asset => 'assets/mascot/lucien_$name.webp';
}
