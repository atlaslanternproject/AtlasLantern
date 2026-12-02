// Impostazioni → Gioco: scelta del modo di tiro (automatico o manuale).
// Nota: oltre le 200 righe; da dividere nel Riordino dadi.
import 'package:flutter/material.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/dice/dice_mode.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_radius.dart';
import '../../../provider/settings_provider.dart';
class DiceModeSelector extends ConsumerStatefulWidget {
  const DiceModeSelector({
    super.key,
  });
  @override
  ConsumerState<DiceModeSelector> createState() =>
      _DiceModeSelectorState();
}
class _DiceModeSelectorState
    extends ConsumerState<DiceModeSelector>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  DiceMode get selectedMode {
      return ref.watch(
          settingsControllerProvider
          );
  }
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: 300,
      ),
    );
  }
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  Future<void> _changeMode(
    DiceMode mode,
  ) async {
    if(mode == selectedMode) return;
    await ref
        .read(settingsControllerProvider.notifier)
        .setDiceMode(mode);
    _controller.forward(
      from: 0,
    );
  }
  Widget _modeTile({
    required DiceMode mode,
    required String title,
    required String description,
    required IconData icon,
  }) {
    final selected =
        selectedMode == mode;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final glow =
            selected
            ? 0.25 +
              (_controller.value * 0.35)
            : 0.0;
        return GestureDetector(
          onTap: () {
            _changeMode(mode);
          },
          child: Container(
            padding:
                const EdgeInsets.all(AtlasSpacing.md),
            decoration:
                BoxDecoration(
              color:
                  selected
                  ? context.atlas.primary
                      .withValues(
                        alpha: 0.25,
                      )
                  : context.atlas.surface,
              borderRadius:
                  BorderRadius.circular(
                    AtlasRadius.md,
                  ),
              border:
                  Border.all(
                    color:
                        selected
                        ? context.atlas.primary
                        : context.atlas.border,
                    width:
                        selected
                        ? 2
                        : 1,
                  ),
              boxShadow:
                  selected
                  ? [
                      BoxShadow(
                        color:
                            context.atlas.primary
                            .withValues(
                              alpha: glow,
                            ),
                        blurRadius:
                            18,
                        spreadRadius:
                            2,
                      )
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color:
                      context.atlas.textPrimary,
                  size:
                      30,
                ),
                const SizedBox(width: AtlasSpacing.md),
                Expanded(
                  child:
                      Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style:
                            TextStyle(
                          color:
                              context.atlas.textPrimary,
                          fontSize:
                              18,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                      const SizedBox(
                        height:
                            6,
                      ),
                      Text(
                        description,
                        style:
                            TextStyle(
                          color:
                              context.atlas.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if(selected)
                  Icon(
                    Icons.check_circle,
                    color:
                        context.atlas.textPrimary,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.diceModeTitle,
          style:
              TextStyle(
            color:
                context.atlas.textPrimary,
            fontSize:
                20,
            fontWeight:
                FontWeight.bold,
          ),
        ),
        const SizedBox(
          height:
              12,
        ),
        _modeTile(
          mode:
              DiceMode.manual,
          title:
              context.l10n.diceModeManual,
          description:
              context.l10n.diceModeManualDescription,
          icon:
              Icons.back_hand,
        ),
        const SizedBox(
          height:
              12,
        ),
        _modeTile(
          mode:
              DiceMode.automatic,
          title:
              context.l10n.diceModeAutomatic,
          description:
              context.l10n.diceModeAutomaticDescription,
          icon:
              Icons.casino,
        ),
      ],
    );
  }
}