// Pulsante "Ripristina impostazioni predefinite" in fondo al menu, sopra Esci.
// Chiede conferma nel pop-up comune; cosa si ripristina: provider/settings_reset.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../provider/settings_reset.dart';

class ResetSettingsButton extends ConsumerWidget {
  const ResetSettingsButton({super.key});

  Future<void> _confirmAndReset(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await showAtlasConfirm(
      context,
      iconAsset: AtlasIcons.setReset,
      title: l10n.settingsReset,
      message: l10n.settingsResetBody,
      confirmText: l10n.settingsResetConfirm,
    );
    if (!ok) return;
    await resetAllSettings(ref);
    if (context.mounted) await showAtlasMessage(context, l10n.settingsResetDone);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      leading: AtlasIcon(AtlasIcons.setReset, color: context.atlas.textSecondary),
      title: Text(
        context.l10n.settingsReset,
        style: TextStyle(color: context.atlas.textSecondary),
      ),
      onTap: () => _confirmAndReset(context, ref),
    );
  }
}
