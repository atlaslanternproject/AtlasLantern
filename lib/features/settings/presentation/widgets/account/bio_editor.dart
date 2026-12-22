// Modulo "Biografia" dentro la card del Profilo (03/12/2026): testo libero scritto
// dal giocatore (massimo 150 caratteri, con contatore) e pulsante Salva.
// Il testo è SOLO del giocatore: l'app non suggerisce né scrive nulla al suo posto.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/widgets/buttons/atlas_primary_button.dart';
import '../../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../../core/widgets/inputs/atlas_text_field.dart';
import '../../../../auth/providers/access_provider.dart';
import '../../../../profile/data/repositories/profile_details_repository.dart';
import '../../../../profile/providers/user_provider.dart';
import '../../../provider/account_provider.dart';

class BioEditor extends ConsumerStatefulWidget {
  const BioEditor({super.key, required this.initial});
  final String initial;

  @override
  ConsumerState<BioEditor> createState() => _BioEditorState();
}

class _BioEditorState extends ConsumerState<BioEditor> {
  late final _controller = TextEditingController(text: widget.initial);
  bool _saving = false;
  bool _failed = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final uid = ref.read(userChangesProvider).value?.uid;
    if (uid == null) return;
    final done = context.l10n.profileBioSaved;
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await ref.read(profileDetailsRepositoryProvider).saveBio(uid, _controller.text);
      ref.invalidate(bioProvider);
      if (mounted) await showAtlasMessage(context, done);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AtlasTextField(
          controller: _controller,
          hintText: l10n.profileBioHint,
          maxLength: maxBioLength,
        ),
        if (_failed) ...[
          const SizedBox(height: AtlasSpacing.sm),
          AtlasErrorBox(message: l10n.accountErrGeneric, lucien: true),
        ],
        const SizedBox(height: AtlasSpacing.sm),
        AtlasPrimaryButton(text: l10n.profileBioSave, loading: _saving, onPressed: _save),
      ],
    );
  }
}
