// Pagina di attesa mostrata mentre si controlla l'accesso (avvio, dopo il login).
// Il router la lascia da solo appena lo stato è pronto: nessuna navigazione qui.
import 'package:flutter/material.dart';
import '../../../../core/widgets/layout/atlas_background.dart';

class LoadingPage extends StatelessWidget {
  const LoadingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: AtlasBackground(
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
