// Barra in alto della Home (Q11-4, 09/12/2026, mockup Main): avatar del personaggio
// attivo con nome e livello e la campanella degli avvisi del DM. Finché non ci sono i
// personaggi: foto del profilo, nome utente e "Nessun personaggio"; il tocco apre la
// pagina Personaggi "in arrivo" con il ritratto che si allarga (character_preview_page.dart).
// Avvisi del DM: "in arrivo" finché non ci sono le campagne (niente numeri sulla campanella).
// Lente (mockup 28/12/2026): accanto alla campanella, apre la ricerca ovunque (/search).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_routes.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/feedback/coming_soon.dart';
import '../../../core/widgets/profile/profile_avatar.dart';
import '../../profile/providers/profile_photo_provider.dart';
import '../../settings/provider/account_provider.dart';
import 'character_preview_page.dart';
import '../../../core/widgets/common/atlas_hover.dart';

/// Misura dell'avatar nella barra.
const double homeAvatarSize = 52;

class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.atlas;
    final l10n = context.l10n;
    final url = ref.watch(profilePhotoUrlProvider).value;
    final name = ref.watch(usernameProvider).value ?? '';
    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            label: l10n.homeAvatarSpoken(name),
            excludeSemantics: true,
            child: AtlasHover(
              circle: true,
              scale: 1.05,
              child: InkWell(
                key: const Key('home-avatar'),
                borderRadius: BorderRadius.circular(homeAvatarSize),
                onTap: () => openCharacterPreview(context, url: url, name: name),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AtlasSpacing.xs),
                  child: Row(
                    children: [
                      Hero(
                        tag: characterPortraitHero,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: p.primary, width: 2),
                          ),
                          child: ProfileAvatar(url: url, size: homeAvatarSize),
                        ),
                      ),
                      const SizedBox(width: AtlasSpacing.sm2),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AtlasText.optionTitle.copyWith(color: p.textPrimary).withTitleFont(context),
                            ),
                            Text(l10n.homeNoCharacter, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AtlasSpacing.sm),
        SizedBox.square(
          dimension: AtlasLayout.minTouchTarget,
          child: IconButton(
            key: const Key('home-search'),
            tooltip: l10n.homeSearch,
            icon: Icon(Icons.search, color: p.textPrimary),
            style: IconButton.styleFrom(
              backgroundColor: p.raisedSurface,
              side: BorderSide(color: p.border),
            ),
            onPressed: () => context.push(AppRoutes.search),
          ),
        ),
        const SizedBox(width: AtlasSpacing.sm),
        SizedBox.square(
          dimension: AtlasLayout.minTouchTarget,
          child: IconButton(
            key: const Key('home-dm-notices'),
            tooltip: l10n.homeDmNotices,
            icon: Icon(Icons.notifications_none, color: p.textPrimary),
            style: IconButton.styleFrom(
              backgroundColor: p.raisedSurface,
              side: BorderSide(color: p.border),
            ),
            onPressed: () => showComingSoon(context, message: l10n.homeDmNoticesSoon),
          ),
        ),
      ],
    );
  }
}
