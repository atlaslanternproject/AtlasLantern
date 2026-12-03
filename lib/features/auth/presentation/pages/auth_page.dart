// Pagina di accesso: immagine d'ingresso + riquadro di accesso (LoginCard),
// con la base comune delle pagine d'ingresso (atlas_entry_page.dart).
import 'package:flutter/material.dart';
import '../../../../core/widgets/layout/atlas_entry_page.dart';
import '../../../../core/widgets/layout/atlas_hero.dart';
import '../widgets/login_card.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AtlasEntryPage(heroAsset: AtlasHero.login, child: LoginCard());
  }
}
