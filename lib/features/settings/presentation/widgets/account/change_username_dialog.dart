// Dialogo "Cambia username" (come profile_username_dialog di AmaterasuTrip):
// stesse regole del nome della registrazione (username_rules.dart) e messaggi
// comuni (username_error_text.dart). Si apre da Profilo solo con le regole S13
// pubblicate (FeatureFlags.accountRulesPublished).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../profile/domain/username_rules.dart';
import '../../../../profile/presentation/username_error_text.dart';
import '../../../../profile/providers/user_provider.dart';
import '../../../provider/account_provider.dart';

Future<void> showChangeUsernameDialog(BuildContext context, String current) {
  return showAtlasPopup<void>(
      context, (_) => _ChangeUsernameDialog(current: current));
}

class _ChangeUsernameDialog extends ConsumerStatefulWidget {
  const _ChangeUsernameDialog({required this.current});
  final String current;

  @override
  ConsumerState<_ChangeUsernameDialog> createState() =>
      _ChangeUsernameDialogState();
}

class _ChangeUsernameDialogState extends ConsumerState<_ChangeUsernameDialog> {
  late final _controller = TextEditingController(text: widget.current);
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final problem = UsernameRules.check(_controller.text);
    if (problem != null) return setState(() => _error = usernameErrorText(context.l10n, problem));
    final navigator = Navigator.of(context);
    final done = context.l10n.profileUsernameChanged;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(userRepositoryProvider)
          .changeUsername(newUsername: _controller.text);
      ref.invalidate(usernameProvider);
      navigator.pop();
      if (navigator.mounted) await showAtlasMessage(navigator.context, done);
    } on UsernameException catch (e) {
      if (mounted) setState(() => _error = usernameErrorText(context.l10n, e.error));
    } catch (e) {
      debugPrint('CAMBIO USERNAME ERRORE: ${e.runtimeType}');
      if (mounted) setState(() => _error = context.l10n.profileUsernameChangeError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AtlasPopup(
      title: l10n.profileUsernameChangeTitle,
      content: TextField(
        controller: _controller,
        maxLength: UsernameRules.maxLength,
        onChanged: (_) => setState(() => _error = null),
        decoration: InputDecoration(
          hintText: l10n.profileUsername,
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.commonCancel),
        ),
        AtlasPopupButton(
          text: l10n.commonConfirm,
          onPressed: _saving ? null : _save,
        ),
      ],
    );
  }
}
