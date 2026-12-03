// Avviso "Nuova versione disponibile" (solo sito, 03/12/2026): quando si torna
// sulla scheda del browser l'app controlla version.json (al massimo ogni
// [updateCheckInterval]) e, se il sito ha una build più nuova, propone di
// ricaricare. "Più tardi" non ripropone la stessa versione fino al prossimo avvio.
// La regola è in decideUpdate (pura, coperta da test).
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../l10n/l10n_extension.dart';
import '../utils/app_info.dart';
import '../widgets/feedback/atlas_popup.dart';
import 'remote_version.dart';

/// Ogni quanto si può controllare (una richiesta piccola al nostro sito).
const Duration updateCheckInterval = Duration(minutes: 30);

DateTime? _lastCheck;
int? _dismissedBuild;

/// true = c'è una build pubblicata più nuova di quella aperta.
bool decideUpdate({required int? current, required int? deployed}) =>
    current != null && deployed != null && deployed > current;

Future<void> checkForUpdate(BuildContext context) async {
  if (!kIsWeb) return;
  final now = DateTime.now();
  if (_lastCheck != null && now.difference(_lastCheck!) < updateCheckInterval) return;
  _lastCheck = now;
  final current = int.tryParse((await AppInfo.info).buildNumber);
  final deployed = await fetchDeployedBuild();
  if (!decideUpdate(current: current, deployed: deployed) || deployed == _dismissedBuild) return;
  if (!context.mounted) return;
  final reload = await showAtlasPopup<bool>(context, (popupContext) {
    final l10n = popupContext.l10n;
    return AtlasPopup(
      icon: Icons.system_update_alt,
      title: l10n.updateNoticeTitle,
      message: l10n.updateNoticeBody,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(popupContext, false),
          child: Text(l10n.updateNoticeLater),
        ),
        AtlasPopupButton(
          text: l10n.updateNoticeReload,
          onPressed: () => Navigator.pop(popupContext, true),
        ),
      ],
    );
  });
  if (reload == true) {
    reloadPage();
  } else {
    _dismissedBuild = deployed;
  }
}
