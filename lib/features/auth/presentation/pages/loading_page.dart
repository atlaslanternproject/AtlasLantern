// Pagina di attesa mostrata mentre si controlla l'accesso (avvio, dopo il login).
// Il router la lascia da solo appena lo stato è pronto: nessuna navigazione qui.
// Se il profilo non si riesce a leggere (es. senza rete) mostra "Riprova" ed "Esci"
// invece di restare bloccata.
// Testi da spostare nei file .arb (tappa Localizzazione).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/atlas_colors.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/buttons/atlas_primary_button.dart';
import '../../../../core/widgets/layout/atlas_background.dart';
import '../../providers/access_provider.dart';
import '../../providers/auth_controller.dart';

class LoadingPage extends ConsumerWidget {
  const LoadingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileError = ref.watch(hasProfileProvider).hasError;
    return Scaffold(
      body: AtlasBackground(
        child: Center(
          child: profileError
              ? const _ProfileErrorView()
              : const CircularProgressIndicator(),
        ),
      ),
    );
  }
}

class _ProfileErrorView extends ConsumerWidget {
  const _ProfileErrorView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(AtlasSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_outlined,
              size: AtlasSpacing.xxl, color: AtlasColors.error),
          const SizedBox(height: AtlasSpacing.md),
          const Text(
            'Impossibile caricare il tuo profilo. Controlla la connessione.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AtlasSpacing.lg),
          AtlasPrimaryButton(
            text: 'Riprova',
            // Riascolta il profilo: se ora si legge, il router porta avanti.
            onPressed: () => ref.invalidate(hasProfileProvider),
          ),
          const SizedBox(height: AtlasSpacing.sm),
          TextButton(
            onPressed: () => ref.read(authControllerProvider).logout(),
            child: const Text('Esci'),
          ),
        ],
      ),
    );
  }
}
