// Riga di stato di un permesso (Permessi, 03/12/2026): icona + testo, mai solo
// colore (regola di Accessibilità). [state]: stato del browser ('granted',
// 'denied', 'prompt', null = non indicato) oppure, nell'app, [appText] fisso.
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/platform/browser_permissions.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';

/// Stato di un permesso del browser (si legge una volta per pagina aperta).
final browserPermissionProvider =
    FutureProvider.autoDispose.family<String?, String>((ref, name) => browserPermissionState(name));

class PermissionStatusRow extends ConsumerWidget {
  const PermissionStatusRow({
    super.key,
    required this.appText,
    this.webText,
    this.browserName,
  });

  /// Testo nell'app (telefono, computer).
  final String appText;

  /// Testo fisso sul sito; se manca e c'è [browserName] si legge lo stato del browser.
  final String? webText;

  /// Nome del permesso per il browser ('camera', 'notifications').
  final String? browserName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    var icon = Icons.info_outline;
    var text = appText;
    if (kIsWeb && webText != null) {
      text = webText!;
    } else if (kIsWeb && browserName != null) {
      final state = ref.watch(browserPermissionProvider(browserName!)).value;
      (icon, text) = switch (state) {
        'granted' => (Icons.check_circle_outline, l10n.permStateGranted),
        'denied' => (Icons.block, l10n.permStateDenied),
        'prompt' => (Icons.help_outline, l10n.permStatePrompt),
        _ => (Icons.info_outline, l10n.permStateUnknown),
      };
    }
    return Row(
      children: [
        Icon(icon, size: 20, color: context.atlas.textPrimary),
        const SizedBox(width: AtlasSpacing.sm),
        Expanded(
          child: Text(text,
              style: TextStyle(color: context.atlas.textPrimary, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}
