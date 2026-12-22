// Scheda "Su questo dispositivo" (Dati e privacy, 03/12/2026):
// - connessione (solo sito: online/offline; altrove non si legge senza plugin);
// - cosa c'è salvato e quanto spazio occupa, voce per voce (04/12/2026):
//   preferenze, storico dei tiri, immagini tenute in memoria (cache);
// - "Svuota cache": libera le immagini in memoria (ritratti) e le rilegge;
//   NON tocca preferenze, storico, account o profilo.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../../core/changelog/changelog.dart';
import '../../../../../core/files/save_text_file.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../../../profile/providers/profile_photo_provider.dart';
import '../../../provider/roll_history_provider.dart';

/// Byte (circa) salvati sul dispositivo: (preferenze, storico dei tiri).
final localDataBytesProvider = FutureProvider.autoDispose<(int, int)>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  var settings = 0, history = 0;
  for (final k in prefs.getKeys()) {
    final size = k.length + '${prefs.get(k)}'.length;
    if (k == rollHistoryStorageKey) {
      history += size;
    } else {
      settings += size;
    }
  }
  return (settings, history);
});

/// "12,3 KB" (una cifra decimale, separatore della lingua: virgola in italiano).
String _kb(int bytes, String locale) =>
    NumberFormat('0.0', locale).format(bytes / 1024);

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
    setState(() {}); // aggiorna lo spazio delle immagini
    await showAtlasMessage(context, context.l10n.dataCacheCleared, iconAsset: AtlasIcons.setCache);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final online = isOnline();
    final (settings, history) = ref.watch(localDataBytesProvider).value ?? (0, 0);
    final images = PaintingBinding.instance.imageCache.currentSizeBytes;
    final style = TextStyle(color: context.atlas.textSecondary);
    Widget line(String label, int bytes) => Padding(
          padding: const EdgeInsets.only(bottom: AtlasSpacing.xs),
          child: Row(children: [
            Expanded(child: Text(label, style: style)),
            Text(l10n.dataSizeKb(_kb(bytes, locale)), style: style),
          ]),
        );
    return AtlasSettingsCard(
      iconAsset: AtlasIcons.setDevice,
      title: l10n.dataDevice,
      subtitle: l10n.dataDeviceSpace(_kb(settings + history + images, locale)),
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
        line(l10n.dataDevicePrefs, settings),
        line(l10n.dataDeviceHistory, history),
        line(l10n.dataDeviceImages, images),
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
