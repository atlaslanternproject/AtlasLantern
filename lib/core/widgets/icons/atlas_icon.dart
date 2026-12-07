// Icone dell'interfaccia disegnate dal proprietario (03/12/2026), in
// assets/icons/ui/: PNG bianche a un colore, 96×96. AtlasIcon le colora con il
// colore che riceve (dai token del tema: spente, attive, tema chiaro), come le
// icone normali di Flutter. Nessuna libreria in più (gli SVG richiederebbero
// flutter_svg: per ora non serve).
// Per aggiungere un'icona: file PNG in assets/icons/ui/ + una costante qui.
import 'package:flutter/material.dart';

/// Percorsi delle icone (nav_* = navigazione, set_* = card delle impostazioni).
class AtlasIcons {
  AtlasIcons._();

  static const _dir = 'assets/icons/ui';

  // Navigazione principale.
  static const navHome = '$_dir/nav_home.png';
  static const navCharacters = '$_dir/nav_personaggi.png';
  static const navCampaigns = '$_dir/nav_campagne.png';
  static const navCompendium = '$_dir/nav_compendio.png';
  static const navSettings = '$_dir/nav_impostazioni.png';

  // Card delle impostazioni.
  static const setAccount = '$_dir/set_account.png';
  static const setProfile = '$_dir/set_profilo.png';
  static const setLanguage = '$_dir/set_lingua.png';
  static const setAppearance = '$_dir/set_aspetto.png';
  static const setGameplay = '$_dir/set_gameplay.png';
  static const setNotifications = '$_dir/set_notifiche.png';
  static const setPrivacy = '$_dir/set_privacy.png';
  static const setPermissions = '$_dir/set_permessi.png';
  static const setInformation = '$_dir/set_informazioni.png';
  static const setNews = '$_dir/set_novita.png';
  static const setCredits = '$_dir/set_crediti.png';
  static const setLogout = '$_dir/set_logout.png';

  // Righe dentro le pagine delle impostazioni (icone del 04/12/2026).
  static const setAccessibility = '$_dir/set_accessibilita.png';
  static const setAnimations = '$_dir/set_animazioni.png';
  static const setBio = '$_dir/set_bio.png';
  static const setCache = '$_dir/set_cache.png';
  static const setFont = '$_dir/set_carattere.png';
  static const setContrast = '$_dir/set_contrasto.png';
  static const setDice = '$_dir/set_dadi.png';
  static const setColorVision = '$_dir/set_daltonismo.png';
  static const setDateFormat = '$_dir/set_data.png';
  static const setTextSize = '$_dir/set_dimensione_testo.png';
  static const setDistance = '$_dir/set_distanze.png';
  static const setEmail = '$_dir/set_email.png';
  static const setSignOutAll = '$_dir/set_esci_ovunque.png';
  static const setExport = '$_dir/set_esporta.png';
  static const setFaq = '$_dir/set_faq.png';
  static const setCamera = '$_dir/set_fotocamera.png';
  static const setGallery = '$_dir/set_galleria.png';
  static const setLicenses = '$_dir/set_licenze.png';
  static const setSignInMethods = '$_dir/set_metodi_accesso.png';
  static const setNavigation = '$_dir/set_navigazione.png';
  static const setOffline = '$_dir/set_offline.png';
  static const setPassword = '$_dir/set_password.png';
  static const setPermissionDenied = '$_dir/set_permesso_negato.png';
  static const setWeight = '$_dir/set_pesi.png';
  static const setLocation = '$_dir/set_posizione.png';
  static const setSearch = '$_dir/set_ricerca.png';
  static const setReset = '$_dir/set_ripristina.png';
  static const setPortrait = '$_dir/set_ritratto.png';
  static const setReport = '$_dir/set_segnala.png';
  static const setSecurity = '$_dir/set_sicurezza.png';
  static const setHistory = '$_dir/set_storico.png';
  static const setDeveloper = '$_dir/set_sviluppatore.png';
  static const setTheme = '$_dir/set_tema.png';
  static const setTexture = '$_dir/set_texture.png';
  static const setVerifyEmail = '$_dir/set_verifica_email.png';
  static const setVibration = '$_dir/set_vibrazione.png';
  // Aggiunte il 07/12/2026.
  static const setDeleteAccount = '$_dir/set_elimina_account.png';
  static const setBeginner = '$_dir/set_principiante.png';
  static const setTerms = '$_dir/set_termini.png';
  static const setTrash = '$_dir/set_cestino.png';
  static const setBackup = '$_dir/set_backup.png';
  static const setImport = '$_dir/set_importa.png';
  static const setNewVersion = '$_dir/set_nuova_versione.png';
  static const setIdea = '$_dir/set_idea.png';
  static const setDevice = '$_dir/set_dispositivo.png';

  /// Segno delle voci "in arrivo".
  static const comingSoon = '$_dir/set_in_arrivo.png';

  static const all = [
    navHome, navCharacters, navCampaigns, navCompendium, navSettings,
    setAccount, setProfile, setLanguage, setAppearance, setGameplay,
    setNotifications, setPrivacy, setPermissions, setInformation, setNews,
    setCredits, setLogout, comingSoon,
    setAccessibility, setAnimations, setBio, setCache, setFont,
    setContrast, setDice, setColorVision, setDateFormat, setTextSize,
    setDistance, setEmail, setSignOutAll, setExport, setFaq,
    setCamera, setGallery, setLicenses, setSignInMethods, setNavigation,
    setOffline, setPassword, setPermissionDenied, setWeight, setLocation,
    setSearch, setReset, setPortrait, setReport, setSecurity,
    setHistory, setDeveloper, setTheme, setTexture, setVerifyEmail,
    setVibration, setDeleteAccount, setBeginner, setTerms, setTrash,
    setBackup, setImport, setNewVersion, setIdea, setDevice,
  ];
}

class AtlasIcon extends StatelessWidget {
  const AtlasIcon(this.asset, {super.key, this.color, this.size, this.semanticLabel});

  /// Una delle costanti di [AtlasIcons].
  final String asset;

  /// Colore dal tema (es. context.atlas.primary); se manca, quello delle icone vicine.
  final Color? color;
  final double? size;

  /// Nome per i lettori di schermo, se l'icona è da sola (senza testo accanto).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) =>
      ImageIcon(AssetImage(asset), color: color, size: size, semanticLabel: semanticLabel);
}
