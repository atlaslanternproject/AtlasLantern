// CREAZIONE — "Indietro" e "Conferma", UNICI per tutte le strade (30/12/2026): Conferma si accende
// quando non manca niente, salva una volta sola (creation_save.dart) e apre la scheda del nuovo
// personaggio, con la Taverna dietro. Se non si salva, il motivo compare qui sopra in parole
// semplici e la bozza resta com'è. [CreationSaving] è la stessa cosa per "Gioca subito così".
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_routes.dart';
import '../../../app/main_shell.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/widgets/feedback/atlas_error_box.dart';
import '../../characters/domain/character_limits.dart';
import '../../characters/providers/character_providers.dart';
import '../data/creation_save.dart';
import '../domain/creation_steps.dart';
import '../domain/creation_view.dart';
import 'creation_buttons.dart';

/// Salvataggio di una pagina della creazione: attesa, errore e apertura della scheda.
mixin CreationSaving<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool saving = false;
  CreationSaveResult? _failed;

  Future<void> saveCreation(CreationView view) async {
    final router = GoRouter.of(context);
    setState(() {
      saving = true;
      _failed = null;
    });
    final r = await ref.read(creationSaverProvider).save(view, lang: Localizations.localeOf(context).languageCode);
    if (!mounted) return;
    if (r.id case final id?) {
      ref.read(navIndexProvider.notifier).select(charactersNavIndex);
      router.go(AppRoutes.home);
      router.push(AppRoutes.character(id));
      return;
    }
    setState(() {
      saving = false;
      _failed = r;
    });
  }

  /// Il motivo per cui non si è salvato (niente se va tutto bene).
  List<Widget> saveError(BuildContext context) {
    // L'elenco serve al salvataggio (massimo 20): si tiene acceso finché si è qui.
    ref.watch(characterListProvider);
    final l10n = context.l10n;
    return [
      if (_failed case final f?) ...[
        AtlasErrorBox(
          key: const Key('creation-save-error'),
          message: f.problem == CreationSaveProblem.full ? l10n.characterLimitReached(maxCharacters) : l10n.creationSaveProblem(f.problem!.name),
          code: f.code,
        ),
        const SizedBox(height: AtlasSpacing.md),
      ],
    ];
  }
}

class CreationConfirm extends ConsumerStatefulWidget {
  const CreationConfirm({super.key, required this.view, this.onBack});

  final CreationView view;
  final VoidCallback? onBack;

  @override
  ConsumerState<CreationConfirm> createState() => _CreationConfirmState();
}

class _CreationConfirmState extends ConsumerState<CreationConfirm> with CreationSaving {
  @override
  Widget build(BuildContext context) {
    final ready = widget.view.done.contains(CreationStep.riepilogo);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ...saveError(context),
      CreationButtons(
        onBack: widget.onBack,
        nextLabel: context.l10n.creationConfirm,
        onNext: ready ? () => saveCreation(widget.view) : null,
        busy: saving,
      ),
    ]);
  }
}
