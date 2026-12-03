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

  /// Segno delle voci "in arrivo".
  static const comingSoon = '$_dir/set_in_arrivo.png';

  static const all = [
    navHome, navCharacters, navCampaigns, navCompendium, navSettings,
    setAccount, setProfile, setLanguage, setAppearance, setGameplay,
    setNotifications, setPrivacy, setPermissions, setInformation, setNews,
    setCredits, setLogout, comingSoon,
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
