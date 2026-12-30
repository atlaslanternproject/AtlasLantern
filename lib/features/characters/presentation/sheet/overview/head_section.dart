// SCHEDA — la testata (disegno "scheda", 30/12/2026): il ritratto nella cornice ornata e, accanto,
// i punti ferita MASSIMI (quelli rimasti non si possono ancora salvare: PROPOSTA-STATO-DI-GIOCO.md)
// con i pulsanti del ritratto, uguali a prima: "Carica un ritratto" / "Cambia" / "Togli". Il cambio
// si vede subito; se non arriva online lo dice qui, con "Riprova" (portrait_outbox.dart).
// Il ritratto si vede solo con FeatureFlags.characterPortraitsEnabled.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../creation/presentation/creation_ornate_frame.dart';
import '../../../data/portrait_outbox.dart';
import '../../../domain/character.dart';
import '../../../providers/character_providers.dart';
import '../../../providers/portrait_providers.dart';
import '../../portrait/ornate_portrait.dart';

class HeadSection extends ConsumerWidget {
  const HeadSection({super.key, required this.character, required this.editable, required this.hitPoints});

  final Character character;
  final bool editable;

  /// Il riquadro dei punti ferita (numbers_section.dart).
  final Widget hitPoints;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(portraitsEnabledProvider)) return hitPoints;
    final l10n = context.l10n;
    final id = character.id;
    final outbox = ref.watch(portraitOutboxProvider);
    final send = ref.read(portraitOutboxProvider.notifier);
    final portrait = ref.watch(characterPortraitProvider(id));
    final cls = ref.watch(catalogLookupProvider)(character.base.build.classes.firstOrNull?.id ?? '');
    Future<void> pick() async {
      final jpeg = await ref.read(portraitPickerProvider)(context);
      if (jpeg != null) await send.put(id, jpeg);
    }

    final frame = Semantics(
      image: portrait != null,
      label: portrait == null ? null : l10n.profilePhoto,
      child: CreationOrnateFrame(cls: cls, portrait: portrait),
    );
    final side = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      hitPoints,
      if (editable) ...[const SizedBox(height: AtlasSpacing.sm), PortraitButtons(present: portrait != null, onPick: pick, onRemove: () => send.put(id, null))],
    ]);
    return LayoutBuilder(builder: (context, c) {
      // Con il testo molto grande su un telefono stretto il ritratto sta sopra.
      final stacked = AtlasLayout.isCramped(c.maxWidth, MediaQuery.textScalerOf(context).scale(1)) && MediaQuery.textScalerOf(context).scale(1) > 1;
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (stacked) ...[
          Center(child: frame),
          const SizedBox(height: AtlasSpacing.sm),
          side,
        ] else
          Row(children: [frame, const SizedBox(width: AtlasSpacing.md), Expanded(child: side)]),
        if (outbox.failed.contains(id)) ...[
          const SizedBox(height: AtlasSpacing.sm),
          AtlasErrorBox(key: const Key('portrait-failed'), message: l10n.portraitNotSent),
          TextButton(
            key: const Key('portrait-retry'),
            style: TextButton.styleFrom(minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget)),
            onPressed: send.retry,
            child: Text(l10n.commonRetry),
          ),
        ] else if (outbox.items.containsKey(id)) ...[
          const SizedBox(height: AtlasSpacing.sm),
          AtlasErrorBox(key: const Key('portrait-waiting'), message: l10n.portraitWaiting, info: true),
        ],
      ]);
    });
  }
}
