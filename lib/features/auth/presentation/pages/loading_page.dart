// Pagina di attesa mostrata mentre si controlla l'accesso (avvio, dopo il login):
// AtlasLoader (simbolo + lanterna) subito, senza il mezzo secondo, perché prende
// il posto della schermata di avvio del browser (web/index.html).
// Il router la lascia da solo appena lo stato è pronto: nessuna navigazione qui.
// Se il profilo non si riesce a leggere (es. senza rete) mostra "Riprova" ed "Esci"
// invece di restare bloccata.
// Testi nei file di traduzione (loadingProfileError, commonRetry, commonExit).
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/brand/atlas_loader.dart';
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
              // 140 = grandezza del simbolo nel sito (web/index.html).
              : const AtlasLoader(size: 140, delay: Duration.zero),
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
          Icon(Icons.cloud_off_outlined,
              size: AtlasSpacing.xxl, color: context.atlas.error),
          const SizedBox(height: AtlasSpacing.md),
          Text(
            context.l10n.loadingProfileError,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AtlasSpacing.lg),
          AtlasPrimaryButton(
            text: context.l10n.commonRetry,
            // Riascolta il profilo: se ora si legge, il router porta avanti.
            onPressed: () => ref.invalidate(hasProfileProvider),
          ),
          const SizedBox(height: AtlasSpacing.sm),
          TextButton(
            onPressed: () => ref.read(authControllerProvider).logout(),
            child: Text(context.l10n.commonExit),
          ),
        ],
      ),
    );
  }
}
