// Voci di Lucien in Impostazioni > Gameplay (Q11-2):
// - "Suggerimenti di Lucien": interruttore (acceso = i fumetti compaiono una volta);
// - "Ripristina i suggerimenti": tornano tutti, una volta ciascuno.
// La guida della prima apertura si rivede da Informazioni ("Guida di Lucien").
import 'package:flutter/material.dart';
import '../../../core/widgets/icons/atlas_icon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../core/widgets/settings/atlas_settings_card.dart';
import '../provider/mascot_provider.dart';

class LucienSettingsCard extends ConsumerWidget {
  const LucienSettingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tips = ref.watch(mascotProvider.select((m) => m.tips));
    final c = ref.read(mascotProvider.notifier);
    return Column(
      children: [
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setLucien,
          title: l10n.lucienTips,
          subtitle: l10n.lucienTipsSubtitle,
          onTap: () => c.setTips(!tips),
          trailing: Switch(
            key: const Key('lucien-tips'),
            value: tips,
            activeThumbColor: context.atlas.primary,
            onChanged: c.setTips,
          ),
        ),
        const SizedBox(height: AtlasSpacing.sm),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setReset,
          title: l10n.lucienTipsReset,
          subtitle: l10n.lucienTipsResetSubtitle,
          onTap: () async {
            await c.resetTips();
            if (context.mounted) await showAtlasMessage(context, l10n.lucienTipsResetDone);
          },
        ),
      ],
    );
  }
}
