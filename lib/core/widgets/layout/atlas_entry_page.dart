// Base comune delle pagine d'ingresso (accesso, registrazione, verifica email,
// crea username): sfondo Atlas, immagine d'ingresso facoltativa e sotto il riquadro,
// centrato e largo al massimo AtlasLayout.formMaxWidth (480 px) con i margini
// di atlas_layout.dart. Il contenuto scorre se non entra nello schermo.
import 'package:flutter/material.dart';
import '../../theme/atlas_layout.dart';
import '../../theme/atlas_spacing.dart';
import 'atlas_background.dart';
import 'atlas_hero.dart';

class AtlasEntryPage extends StatelessWidget {
  const AtlasEntryPage({super.key, required this.child, this.heroAsset});

  /// Riquadro della pagina (es. LoginCard).
  final Widget child;

  /// Immagine d'ingresso (AtlasHero.login / AtlasHero.register); null = nessuna.
  final String? heroAsset;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final inset = AtlasLayout.sideInset(width, AtlasLayout.formMaxWidth);
    return Scaffold(
      body: AtlasBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (heroAsset != null) AtlasHero(asset: heroAsset!),
                      const SizedBox(height: AtlasSpacing.sm2),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: inset),
                        child: child,
                      ),
                      const SizedBox(height: AtlasSpacing.xl),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
