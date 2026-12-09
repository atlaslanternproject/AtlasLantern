// COMPENDIO — pop-up "Accendi" delle luci (F4, 09/12/2026): torcia, candela, lampada,
// lanterne. Usa la regola REG037 (LightTimer): il tempo si scala A MANO ("Passano 10
// minuti"), niente orologio vero; promemoria quando resta poco, avviso quando si spegne.
// Il contatore non si salva: l'inventario della scheda lo terrà quando arriverà.
// Il DM decide quanto tempo passa (l'app non decide al posto suo).
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../rules/rules.dart';

/// Minuti scalati da ogni tocco di "Passano 10 minuti" (se troppo pochi: cambiare qui).
const int lightStepMinutes = 10;

Future<void> showLightTimer(BuildContext context, String name, int minutes) =>
    showAtlasPopup<void>(context, (_) => _LightTimerPopup(name: name, minutes: minutes));

class _LightTimerPopup extends StatefulWidget {
  const _LightTimerPopup({required this.name, required this.minutes});

  final String name;
  final int minutes;

  @override
  State<_LightTimerPopup> createState() => _LightTimerPopupState();
}

class _LightTimerPopupState extends State<_LightTimerPopup> {
  late LightTimer _timer = LightTimer.lit(widget.minutes);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final left = _timer.remainingMinutes;
    final time = left % 60 == 0 ? l10n.compItemHours(left ~/ 60) : l10n.compItemMinutes(left);
    return AtlasPopup(
      icon: _timer.isOut ? Icons.dark_mode_outlined : Icons.local_fire_department_outlined,
      title: l10n.compLightTitle(widget.name),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _timer.isOut ? l10n.compLightOut : l10n.compLightLeft(time),
            key: const Key('light-left'),
            style: AtlasText.sectionTitle.copyWith(color: p.textPrimary),
            textAlign: TextAlign.center,
          ),
          if (_timer.needsReminder) ...[
            const SizedBox(height: AtlasSpacing.sm),
            Text(l10n.compLightReminder, key: const Key('light-reminder'),
                style: AtlasText.optionTitle.copyWith(color: p.textPrimary), textAlign: TextAlign.center),
          ],
          const SizedBox(height: AtlasSpacing.md),
          Text(l10n.compLightManual, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
        ],
      ),
      actions: [
        if (!_timer.isOut)
          AtlasPopupButton(
            key: const Key('light-pass'),
            text: l10n.compLightPass,
            onPressed: () => setState(() => _timer = _timer.advance(lightStepMinutes)),
          ),
        AtlasPopupButton(text: l10n.compClose, onPressed: () => Navigator.pop(context)),
      ],
    );
  }
}
