// Percorsi delle pagine dell'app, scritti in un solo posto.
// Se si aggiunge una pagina: aggiungerla qui, in router.dart
// e, se serve, nelle liste di access_rules.dart.
class AppRoutes {
  const AppRoutes._();

  static const String login = '/';
  static const String register = '/register';
  static const String googleAuth = '/google-auth';
  static const String loading = '/loading';
  static const String verifyEmail = '/verify-email';
  static const String createUsername = '/create-username';
  static const String home = '/home';
  // Ricerca ovunque (mockup 28/12/2026): si apre dalla lente della Mappa.
  static const String search = '/search';
  // Compendio (Q11-3): l'ingresso è una scheda della Home; le categorie sono pagine.
  static const String compendium = '/compendium';
  static String compendiumCategory(String category) => '$compendium/$category';
  static const String compendiumFavorites = '$compendium/favorites';
  static String compendiumCompare(String a, String b) => '$compendium/compare?a=$a&b=$b';
  // Personaggi (F5.3): l'elenco è una scheda della Home (Taverna); la scheda è una pagina.
  static const String characters = '/characters';
  static String character(String id) => '$characters/$id';
  static String characterPdf(String id) => '$characters/$id/pdf';
  static String characterLevelUp(String id) => '$characters/$id/level-up';

  /// Pagina Riposo (stato di gioco); [long] = riposo lungo.
  static String characterRest(String id, {required bool long}) => '$characters/$id/rest?kind=${long ? 'long' : 'short'}';

  /// Creazione del personaggio (29/12/2026): i quattro modi e "Ti guido io".
  static const String creation = '/create';
  static const String creationGuided = '/create/guided';
  static const String creationQuick = '/create/quick';
  static const String creationRandom = '/create/random';
  static const String creationReady = '/create/ready';
  static String creationReadyOne(String classId) => '$creationReady/$classId';
  // Sottopagine delle impostazioni (menu a card come AmaterasuTrip).
  static const String accountSettings = '/settings/account';
  static const String profileSettings = '/settings/profile';
  static const String achievements = '/settings/profile/achievements'; // Q11-6
  static const String languageSettings = '/settings/language';
  static const String appearanceSettings = '/settings/appearance';
  static const String accessibilitySettings = '/settings/accessibility';
  static const String gameplaySettings = '/settings/gameplay';
  static const String notificationSettings = '/settings/notifications';
  static const String vibrationSettings = '/settings/notifications/vibration';
  static const String soundSettings = '/settings/notifications/sounds';
  static const String dataPrivacySettings = '/settings/data-privacy';
  static const String informationSettings = '/settings/information';
  static const String newsSettings = '/settings/news';
  static const String privacyPolicy = '/settings/privacy-policy';
  static const String terms = '/settings/terms';
  static const String faq = '/settings/faq';
  static const String developer = '/settings/developer';
  // Revisione compendio (modalità sviluppatore, 08/12/2026).
  static const String compendiumReview = '/settings/developer/compendium';
  static String compendiumReviewEntry(String id) => '$compendiumReview/$id';
  static const String groupList = '/settings/developer/group';
  // Prova icone e contrasti (modalità sviluppatore, 08/12/2026 sera).
  static const String devContrast = '/settings/developer/contrast';
  static const String devMascot = '/settings/developer/mascot';
  static const String devMissing = '/settings/developer/missing';
  static const String permissionsSettings = '/settings/permissions';
}
