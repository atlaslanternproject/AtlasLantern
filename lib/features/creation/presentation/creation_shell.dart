// CREAZIONE — la pagina delle altre strade (Scheda veloce, Casuale, Pronti): intestazione fissa,
// larghezza dei disegni e contenuto che scorre, con le stesse misure di "Ti guido io". Mentre il
// compendio si carica mostra l'attesa (30/12/2026).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/widgets/brand/atlas_loader.dart';
import '../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../core/widgets/layout/atlas_page_inset.dart';
import '../data/creation_view_provider.dart';
import 'creation_theme.dart';

class CreationShell extends ConsumerWidget {
  const CreationShell({super.key, required this.title, this.subtitle, this.onBack, required this.builder});

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;

  /// Contenuto, costruito solo quando le voci del compendio ci sono.
  final List<Widget> Function(BuildContext context) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ready = ref.watch(creationReadyProvider);
    // Testo grande su telefono stretto: il titolo scorre con il resto, sennò non resta spazio.
    final together = AtlasLayout.isCramped(MediaQuery.sizeOf(context).width, MediaQuery.textScalerOf(context).scale(1));
    return CreationTheme(child: AtlasFixedHeaderPage(
      compactOnPhone: true,
      scrollsWithBody: together,
      title: title,
      subtitle: subtitle,
      onBack: onBack ?? () => context.pop(),
      contentWidth: (available) => AtlasLayout.creationContentWidth(available, screenWidth: MediaQuery.sizeOf(context).width),
      body: !ready
          ? const Center(child: AtlasLoader())
          : Builder(builder: (context) {
              final inset = AtlasPageInset.of(context);
              final padding = EdgeInsets.fromLTRB(inset, 0, inset, AtlasLayout.isPhone(context) ? AtlasSpacing.sm2 : AtlasSpacing.lg);
              final content = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: builder(context));
              return together
                  ? Padding(padding: padding, child: content)
                  : SingleChildScrollView(key: const Key('creation-scroll'), padding: padding, child: content);
            }),
    ));
  }
}
