// CREAZIONE — custode della bozza (30/12/2026): appena si sa chi guarda (creationReadyProvider),
// toglie le scelte di voci che non si vedono più, per esempio dopo essere usciti dalla lista del
// gruppo con la bozza a metà. Avvolge le pagine che usano la bozza; non disegna niente.
// Quando si chiude la pagina salva ciò che si stava scrivendo.
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/creation_draft_provider.dart';
import '../data/creation_save.dart';
import '../data/creation_view_provider.dart';
import '../domain/creation_draft_codec.dart';
import '../domain/creation_prune.dart';

class CreationDraftGuard extends ConsumerStatefulWidget {
  const CreationDraftGuard({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<CreationDraftGuard> createState() => _CreationDraftGuardState();
}

class _CreationDraftGuardState extends ConsumerState<CreationDraftGuard> {
  late final CreationDraftNotifier _drafts = ref.read(creationDraftProvider.notifier);

  @override
  void initState() {
    super.initState();
    _drafts.loaded.then((_) {
      _check();
      if (mounted) ref.read(creationSaverProvider).resume();
    });
    ref.listenManual(creationReadyProvider, (_, _) => _check());
    ref.listenManual(creationCatalogProvider, (_, _) => _check());
  }

  void _check() {
    if (!mounted || !ref.read(creationReadyProvider)) return;
    final now = ref.read(creationDraftProvider);
    final clean = pruneDraft(now, ref.read(creationCatalogProvider));
    if (jsonEncode(draftToJson(clean)) != jsonEncode(draftToJson(now))) _drafts.update((_) => clean);
  }

  @override
  void dispose() {
    _drafts.flush();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
