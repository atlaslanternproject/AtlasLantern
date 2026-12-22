// Impostazioni → Gameplay: scelta della modalità di tiro (Manuale o Automatico),
// salvata con il controller delle impostazioni. Ogni scelta è una DiceModeTile
// (dice_mode_tile.dart); qui solo l'elenco e l'animazione dell'alone (300 ms).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/dice/dice_mode.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../provider/settings_provider.dart';
import 'dice_mode_tile.dart';

class DiceModeSelector extends ConsumerStatefulWidget {
  const DiceModeSelector({super.key});

  @override
  ConsumerState<DiceModeSelector> createState() => _DiceModeSelectorState();
}

class _DiceModeSelectorState extends ConsumerState<DiceModeSelector>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );

  DiceMode get selectedMode => ref.watch(settingsControllerProvider);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _changeMode(DiceMode mode) async {
    if (mode == selectedMode) return;
    await ref.read(settingsControllerProvider.notifier).setDiceMode(mode);
    _controller.forward(from: 0);
  }

  Widget _tile(DiceMode mode, String title, String description, IconData icon) {
    final selected = selectedMode == mode;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => DiceModeTile(
        title: title,
        description: description,
        icon: icon,
        selected: selected,
        // L'alone cresce da 0,25 a 0,60 quando si cambia scelta.
        glow: selected ? 0.25 + (_controller.value * 0.35) : 0.0,
        onTap: () => _changeMode(mode),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.diceModeTitle,
          style: AtlasText.sectionTitle.copyWith(color: context.atlas.textPrimary),
        ),
        const SizedBox(height: AtlasSpacing.sm2),
        _tile(DiceMode.manual, l10n.diceModeManual, l10n.diceModeManualDescription,
            Icons.back_hand),
        const SizedBox(height: AtlasSpacing.sm2),
        _tile(DiceMode.automatic, l10n.diceModeAutomatic,
            l10n.diceModeAutomaticDescription, Icons.casino),
      ],
    );
  }
}
