// PERSONAGGI — il ritratto dentro ingranaggio > Modifica (30/12/2026, richiesta di Yato: prima i
// pulsanti stavano sulla scheda): anteprima nella cornice, "Carica un ritratto" / "Cambia" / "Togli"
// (con conferma). Il cambio è subito attivo, non aspetta "Salva": una riga lo dice.
// [PortraitSendStatus]: "non è arrivato online" con "Riprova", o "in arrivo"; si vede anche sulla
// scheda (head_section.dart). Si vede solo con FeatureFlags.characterPortraitsEnabled.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/media/atlas_image_viewer.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../creation/presentation/creation_ornate_frame.dart';
import '../../data/portrait_outbox.dart';
import '../../domain/character.dart';
import '../../providers/character_providers.dart';
import '../../providers/portrait_providers.dart';
import 'ornate_portrait.dart';

class PortraitEditor extends ConsumerWidget {
  const PortraitEditor({super.key, required this.character});

  final Character character;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(portraitsEnabledProvider)) return const SizedBox.shrink();
    final l10n = context.l10n;
    final id = character.id;
    final send = ref.read(portraitOutboxProvider.notifier);
    final portrait = ref.watch(characterPortraitProvider(id));
    final cls = ref.watch(catalogLookupProvider)(character.base.build.classes.firstOrNull?.id ?? '');
    Future<void> pick() async {
      final jpeg = await ref.read(portraitPickerProvider)(context);
      if (jpeg != null) await send.put(id, jpeg);
    }

    Future<void> remove() async {
      final ok = await showAtlasConfirm(context,
          title: l10n.portraitRemoveTitle, message: l10n.portraitRemoveBody(character.base.name), confirmText: l10n.portraitRemove, destructive: true);
      if (ok) await send.put(id, null);
    }

    final frame = AtlasZoomableImage(image: portrait, label: l10n.profilePhoto, child: CreationOrnateFrame(cls: cls, portrait: portrait));
    final buttons = PortraitButtons(present: portrait != null, onPick: pick, onRemove: remove);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LayoutBuilder(builder: (context, c) {
        if (AtlasLayout.isCramped(c.maxWidth, MediaQuery.textScalerOf(context).scale(1))) {
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Center(child: frame), const SizedBox(height: AtlasSpacing.sm), buttons]);
        }
        return Row(children: [frame, const SizedBox(width: AtlasSpacing.md), Expanded(child: buttons)]);
      }),
      const SizedBox(height: AtlasSpacing.sm),
      Text(l10n.portraitNow, style: AtlasText.subtitle.copyWith(color: context.atlas.textSecondary)),
      PortraitSendStatus(characterId: id),
      const SizedBox(height: AtlasSpacing.md),
    ]);
  }
}

/// Vuoto se il ritratto è già online.
class PortraitSendStatus extends ConsumerWidget {
  const PortraitSendStatus({super.key, required this.characterId});

  final String characterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final outbox = ref.watch(portraitOutboxProvider);
    final failed = outbox.failed.contains(characterId);
    if (!failed && !outbox.items.containsKey(characterId)) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: AtlasSpacing.sm),
      if (failed) ...[
        AtlasErrorBox(key: const Key('portrait-failed'), message: l10n.portraitNotSent),
        TextButton(
          key: const Key('portrait-retry'),
          style: TextButton.styleFrom(minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget)),
          onPressed: ref.read(portraitOutboxProvider.notifier).retry,
          child: Text(l10n.commonRetry),
        ),
      ] else
        AtlasErrorBox(key: const Key('portrait-waiting'), message: l10n.portraitWaiting, info: true),
    ]);
  }
}
