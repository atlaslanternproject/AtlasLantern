// PERSONAGGI — sezione "Ritratto" della scheda (30/12/2026): la cornice ornata con l'immagine, o con
// l'icona della classe se non c'è, e "Carica un ritratto" / "Cambia" / "Togli". Il cambio si vede
// subito; se non arriva online lo dice qui, con "Riprova" (portrait_outbox.dart): il personaggio è
// comunque salvo. Si vede solo con FeatureFlags.characterPortraitsEnabled.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../creation/presentation/creation_ornate_frame.dart';
import '../../data/portrait_outbox.dart';
import '../../domain/character.dart';
import '../../providers/character_providers.dart';
import '../../providers/portrait_providers.dart';
import '../portrait/ornate_portrait.dart';
import 'sheet_section.dart';

class PortraitSection extends ConsumerWidget {
  const PortraitSection({super.key, required this.character});

  final Character character;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

    return SheetSection(
      icon: AtlasIcon(AtlasIcons.setPortrait, color: context.atlas.primary),
      title: l10n.profilePhoto,
      children: [
        Center(
          child: Semantics(
            image: portrait != null,
            label: portrait == null ? null : l10n.profilePhoto,
            child: CreationOrnateFrame(cls: cls, portrait: portrait),
          ),
        ),
        const SizedBox(height: AtlasSpacing.md),
        if (outbox.failed.contains(id)) ...[
          AtlasErrorBox(key: const Key('portrait-failed'), message: l10n.portraitNotSent),
          TextButton(
            key: const Key('portrait-retry'),
            style: TextButton.styleFrom(minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget)),
            onPressed: send.retry,
            child: Text(l10n.commonRetry),
          ),
        ] else if (outbox.items.containsKey(id)) ...[
          AtlasErrorBox(key: const Key('portrait-waiting'), message: l10n.portraitWaiting, info: true),
          const SizedBox(height: AtlasSpacing.sm),
        ],
        PortraitButtons(present: portrait != null, onPick: pick, onRemove: () => send.put(id, null)),
      ],
    );
  }
}
