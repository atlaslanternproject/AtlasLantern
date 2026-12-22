// "Prova Lucien" (modalità sviluppatore, Q11-2): Lucien grande con l'espressione
// scelta, il fumetto e i 15 pulsanti delle espressioni (nomi tecnici, stabili).
// Interruttori: "palpebre e bocca" SPERIMENTALI (mascot_live_switch.dart, solo in
// memoria) e "parla" (muove la bocca sperimentale). Nessun dato salvato.
// [initial] serve alle foto di prova (banco tool/layout_main.dart).
import 'package:flutter/material.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/cards/atlas_card.dart';
import '../../../../core/widgets/mascot/atlas_mascot.dart';
import '../../../../core/widgets/mascot/atlas_speech_bubble.dart';
import '../../../../core/widgets/mascot/lucien_mood.dart';
import '../../../../core/widgets/mascot/mascot_live_switch.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../provider/dev_mode_provider.dart';
import '../widgets/settings_subpage.dart';

class DevMascotPage extends ConsumerStatefulWidget {
  const DevMascotPage({super.key, this.initial = LucienMood.saluta});

  final LucienMood initial;

  @override
  ConsumerState<DevMascotPage> createState() => _DevMascotPageState();
}

class _DevMascotPageState extends ConsumerState<DevMascotPage> {
  late LucienMood _mood = widget.initial;
  bool _talk = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    if (!ref.watch(devModeProvider).enabled) {
      return SettingsSubpage(title: l10n.devMascot, subtitle: l10n.devModeOff, children: const []);
    }
    final live = ref.watch(mascotLiveFaceProvider);
    Widget toggle(String title, String subtitle, bool value, ValueChanged<bool> set) => AtlasSettingsCard(
      iconAsset: AtlasIcons.devLucien,
      title: title,
      subtitle: subtitle,
      onTap: () => set(!value),
      trailing: Switch(value: value, activeThumbColor: p.primary, onChanged: set),
    );
    return SettingsSubpage(
      title: l10n.devMascot,
      subtitle: l10n.devMascotSubtitle,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AtlasMascot(mood: _mood, size: 180, talking: _talk),
            Expanded(
              child: AtlasSpeechBubble(key: ValueKey(_mood), speaker: l10n.mascotName, text: l10n.guideStep1),
            ),
          ],
        ),
        AtlasCard(
          child: Wrap(
            spacing: AtlasSpacing.sm,
            runSpacing: AtlasSpacing.sm,
            children: [
              for (final m in LucienMood.values)
                ChoiceChip(
                  label: Text(m.name),
                  selected: m == _mood,
                  onSelected: (_) => setState(() => _mood = m),
                ),
            ],
          ),
        ),
        toggle(
          l10n.devMascotLive,
          l10n.devMascotLiveSubtitle,
          live,
          ref.read(mascotLiveFaceProvider.notifier).set,
        ),
        toggle(l10n.devMascotTalk, l10n.devMascotTalkSubtitle, _talk, (v) => setState(() => _talk = v)),
      ],
    );
  }
}
