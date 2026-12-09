// Le 16 espressioni di Lucien, la mascotte (Q11-2; set "mascotte_v3" dal 09/12/2026).
// Ogni espressione ha la sua immagine in assets/mascot/ (512 px, WebP, fondo
// trasparente, tutte allineate allo STESSO punto d'appoggio in basso: Lucien non si
// sposta cambiando espressione) e un effetto disegnato sopra (mascot_effects.dart).
// Le immagini sono state generate con AI e sono del proprietario: per una
// pubblicazione futura serviranno immagini con diritti chiari (QUESTIONARIO-11).
// Per rigenerarle: risorse/Lucien Vael/webp_v3.mjs (fuori dal repository) su mascotte_v3.
// Per aggiungere un'espressione: immagine lucien_<nome>.webp + una riga qui sotto.
// Quale espressione per quale argomento: LucienMoods qui sotto (un solo posto).

/// Effetti disegnati sopra Lucien (come nel mockup LucienVettoriale).
enum MascotEffect { none, spark, bang, quest, dots, scrib, drop, aura }

enum LucienMood {
  saluta(MascotEffect.none),
  neutro(MascotEffect.none),
  serio(MascotEffect.none),
  ghigno(MascotEffect.spark),
  compiaciuto(MascotEffect.spark),
  ride(MascotEffect.spark),
  sorpreso(MascotEffect.bang),
  confuso(MascotEffect.quest),
  annoiato(MascotEffect.dots),
  scocciato(MascotEffect.scrib),
  imbarazzato(MascotEffect.drop),
  magia(MascotEffect.aura),
  grimorioLegge(MascotEffect.none, 'grimorio_legge'),
  grimorioStudia(MascotEffect.none, 'grimorio_studia'),
  grimorioMagia(MascotEffect.aura, 'grimorio_magia'),
  indica(MascotEffect.none);

  const LucienMood(this.effect, [this._file]);

  final MascotEffect effect;
  final String? _file;

  /// Percorso dell'immagine (nome stabile, non tradotto).
  String get asset => 'assets/mascot/lucien_${_file ?? name}.webp';
}

/// Abbinamenti argomento → espressione (richiesta del proprietario, 09/12/2026).
abstract final class LucienMoods {
  /// Ricerca senza risultati.
  static const searchEmpty = LucienMood.confuso;

  /// Avvisi importanti (09/12/2026, scelta del proprietario): conferma prima di cancellare
  /// (showAtlasConfirm con destructive), errori di salvataggio o connessione
  /// (AtlasErrorBox), più di 3 oggetti in sintonia e carico oltre il limite (quando ci
  /// sarà la scheda: regole REG035 e REG031).
  static const important = LucienMood.serio;

  /// Biblioteca (presentazione).
  static const library = LucienMood.grimorioLegge;

  /// Biblioteca (riquadri da studiare) e regole cambiate nel 2024.
  static const study = LucienMood.grimorioStudia;

  /// Incantesimi.
  static const spells = LucienMood.grimorioMagia;
}
