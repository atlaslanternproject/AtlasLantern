// Pagina di registrazione: immagine d'ingresso + riquadro di registrazione
// (RegisterCard), con la base comune delle pagine d'ingresso (atlas_entry_page.dart).
import 'package:flutter/material.dart';
import '../../../../core/widgets/layout/atlas_entry_page.dart';
import '../../../../core/widgets/layout/atlas_hero.dart';
import '../widgets/register_card.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AtlasEntryPage(heroAsset: AtlasHero.register, child: RegisterCard());
  }
}
