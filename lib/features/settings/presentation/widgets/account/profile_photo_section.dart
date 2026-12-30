// Contenuto della card "Ritratto" in Profilo: anteprima, "Scegli immagine",
// "Rimuovi". Visibile solo con FeatureFlags.profilePhotoEnabled (Storage attivo).
// Scelta + ritaglio a cerchio con il componente unico (core/media/pick_image_flow.dart);
// si salva un JPEG quadrato 512 px qualità 85, meno di 1 MB (profile_photo_repository.dart).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/widgets/media/atlas_image_viewer.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../../core/media/pick_image_flow.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/utils/error_description.dart';
import '../../../../../core/widgets/media/atlas_crop_shape.dart';
import '../../../../../core/widgets/profile/profile_avatar.dart';
import '../../../../profile/data/profile_photo_repository.dart';
import '../../../../profile/providers/profile_photo_provider.dart';

class ProfilePhotoSection extends ConsumerStatefulWidget {
  const ProfilePhotoSection({super.key});

  @override
  ConsumerState<ProfilePhotoSection> createState() => _ProfilePhotoSectionState();
}

class _ProfilePhotoSectionState extends ConsumerState<ProfilePhotoSection> {
  bool _busy = false;
  String? _error;

  Future<void> _run(Future<void> Function() task) async {
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await task();
      // Il file ha sempre lo stesso nome: si toglie dalla memoria la foto
      // vecchia, così si vede subito quella nuova.
      final oldUrl = ref.read(profilePhotoUrlProvider).value;
      if (oldUrl != null) await NetworkImage(oldUrl).evict();
      ref.invalidate(profilePhotoUrlProvider);
    } on PhotoException catch (e) {
      if (mounted) {
        setState(() => _error = e.error == PhotoError.tooBig
            ? l10n.profilePhotoTooBig
            : l10n.profilePhotoError);
      }
    } catch (e) {
      // Codice e messaggio (non il nome compresso del tipo): solo dati tecnici.
      debugPrint('RITRATTO ERRORE: ${describeError(e)}');
      if (mounted) setState(() => _error = l10n.profilePhotoError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _choose() async {
    final repo = ref.read(profilePhotoRepositoryProvider);
    // Pop-up di spiegazione, scelta, ritaglio: null = annullato in un punto qualsiasi.
    final jpeg = await pickAndCropImage(context, shape: AtlasCropShape.portrait);
    if (jpeg == null || !mounted) return;
    await _run(() => repo.uploadPhoto(jpeg));
  }

  void _remove() {
    final repo = ref.read(profilePhotoRepositoryProvider);
    _run(repo.deletePhoto);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final url = ref.watch(profilePhotoUrlProvider).value;
    return Column(
      children: [
        AtlasZoomableImage(
          image: url == null || url.isEmpty ? null : NetworkImage(url),
          label: l10n.profilePhoto,
          circle: true,
          child: ProfileAvatar(url: url, size: 96),
        ),
        if (_error != null) ...[
          const SizedBox(height: AtlasSpacing.sm),
          AtlasErrorBox(message: _error!),
        ],
        const SizedBox(height: AtlasSpacing.md),
        Wrap(
          spacing: AtlasSpacing.sm,
          children: [
            OutlinedButton.icon(
              onPressed: _busy ? null : _choose,
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(l10n.profilePhotoChoose),
            ),
            if (url != null)
              TextButton(
                onPressed: _busy ? null : _remove,
                child: Text(l10n.profilePhotoRemove),
              ),
          ],
        ),
        Text(l10n.profilePhotoLimits,
            style: TextStyle(color: context.atlas.textMuted)),
      ],
    );
  }
}
