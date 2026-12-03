// Scheda "Su questo dispositivo" (Dati e privacy, 03/12/2026):
// - connessione (solo sito: online/offline; altrove non si legge senza plugin);
// - spazio usato dalle preferenze e dallo storico dei tiri;
// - "Svuota cache": libera le immagini in memoria (ritratti) e le rilegge;
//   NON tocca preferenze, storico, account o profilo.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../../core/changelog/changelog.dart';
import '../../../../../core/files/save_text_file.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../../../profile/providers/profile_photo_provider.dart';

/// Byte (circa) delle preferenze salvate sul dispositivo.
final localDataBytesProvider = FutureProvider.autoDispose<int>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  var total = 0;
  for (final k in prefs.getKeys()) {
    total += k.length + '${prefs.get(k)}'.length;
  }
  return total;
});

class DeviceDataCard extends ConsumerStatefulWidget {
  const DeviceDataCard({super.key});

  @override
  ConsumerState<DeviceDataCard> createState() => _DeviceDataCardState();
}

class _DeviceDataCardState extends ConsumerState<DeviceDataCard> {
  bool _open = false;

  Future<void> _clearCache() async {
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
    ref.invalidate(profilePhotoUrlProvider);
    ref.invalidate(changelogProvider);
    await showAtlasMessage(context, context.l10n.dataCacheCleared, icon: Icons.cleaning_services);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final online = isOnline();
    final bytes = ref.watch(localDataBytesProvider).value ?? 0;
    final kb = (bytes / 1024).toStringAsFixed(1);
    final style = TextStyle(color: context.atlas.textSecondary);
    return AtlasSettingsCard(
      icon: Icons.storage_outlined,
      title: l10n.dataDevice,
      subtitle: l10n.dataDeviceSpace(kb),
      expanded: _open,
      onTap: () => setState(() => _open = !_open),
      children: [
        if (online != null)
          Row(children: [
            Icon(online ? Icons.wifi : Icons.wifi_off, color: context.atlas.textSecondary),
            const SizedBox(width: AtlasSpacing.sm),
            Expanded(child: Text(online ? l10n.dataOnline : l10n.dataOffline, style: style)),
          ]),
        const SizedBox(height: AtlasSpacing.sm),
        Text(l10n.dataDeviceBody, style: style),
        const SizedBox(height: AtlasSpacing.sm),
        OutlinedButton.icon(
          icon: const Icon(Icons.cleaning_services_outlined),
          label: Text(l10n.dataClearCache),
          onPressed: _clearCache,
        ),
      ],
    );
  }
}
