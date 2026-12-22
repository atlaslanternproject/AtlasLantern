// Pagina Personaggi "in arrivo" aperta dall'avatar della Home (Q11-4, 09/12/2026,
// mockup Scheda): il ritratto si allarga dall'avatar fino all'intestazione (Hero),
// poi il nome e il messaggio "in arrivo". Quando ci saranno i personaggi qui ci sarà
// la scheda del personaggio attivo. Con "Riduci animazioni" il ritratto non vola:
// la pagina compare in dissolvenza (lo fa Flutter da solo con disableAnimations).
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../core/widgets/profile/profile_avatar.dart';

/// Etichetta comune del ritratto che vola (Home → Personaggi).
const String characterPortraitHero = 'character-portrait';

/// Misura del ritratto nell'intestazione.
const double _portraitSize = 160;

void openCharacterPreview(
  BuildContext context, {
  required String? url,
  required String name,
}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => CharacterPreviewPage(url: url, name: name),
    ),
  );
}

class CharacterPreviewPage extends StatelessWidget {
  const CharacterPreviewPage({
    super.key,
    required this.url,
    required this.name,
  });
  final String? url;
  final String name;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final l10n = context.l10n;
    return AtlasFixedHeaderPage(
      title: l10n.navPageTitle(l10n.navCharacters, l10n.navCharactersPage),
      onBack: () => Navigator.of(context).pop(),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AtlasSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Hero(
                tag: characterPortraitHero,
                child: ProfileAvatar(url: url, size: _portraitSize),
              ),
              const SizedBox(height: AtlasSpacing.md),
              Text(
                name,
                textAlign: TextAlign.center,
                style: AtlasText.cardTitle
                    .copyWith(color: p.textPrimary)
                    .withTitleFont(context),
              ),
              const SizedBox(height: AtlasSpacing.sm),
              Text(
                l10n.homeCharactersSoon,
                textAlign: TextAlign.center,
                style: AtlasText.body.copyWith(color: p.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
