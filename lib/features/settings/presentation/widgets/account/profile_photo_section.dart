// Contenuto della card "Ritratto" in Profilo: anteprima, "Scegli immagine",
// "Rimuovi". Visibile solo con FeatureFlags.profilePhotoEnabled (Storage attivo).
// Limiti (512 px, 1 MB, JPEG/PNG/WebP) in profile_photo_repository.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/utils/error_description.dart';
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

  void _choose() {
    // Come AmaterasuTrip: la finestra di scelta parte SUBITO dal clic, senza
    // nessuna attesa prima (sul web il browser può bloccarla se non è "dal clic").
    final repo = ref.read(profilePhotoRepositoryProvider);
    final picking = repo.pickPhoto();
    _run(() async {
      final file = await picking;
      if (file != null) await repo.uploadPhoto(file); // null = scelta annullata
    });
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
        ProfileAvatar(url: url, size: 96),
        if (_error != null) ...[
          const SizedBox(height: AtlasSpacing.sm),
          Text(_error!, style: TextStyle(color: context.atlas.error)),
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
