// CREAZIONE — "Personaggio casuale" (disegni "casuale-regole" e "casuale", 30/12/2026): prima le
// regole del gioco (random_rules.dart), poi il risultato con le righe da bloccare
// (random_result.dart). Sempre 1° livello. Niente nome: lo scrive il giocatore. "Tieni questo
// personaggio" lo mette nella bozza e apre il Riepilogo. La sorte è in creation_random.dart.
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/app_routes.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../data/creation_view_provider.dart';
import '../../domain/creation_draft.dart';
import '../../domain/creation_random.dart';
import '../../domain/creation_steps.dart';
import '../../domain/creation_view.dart';
import '../creation_replace.dart';
import '../creation_shell.dart';
import 'random_result.dart';
import 'random_rules.dart';

/// Generatore dei tiri (nei test: uno con il seme fisso).
final creationRandomProvider = Provider<Random>((ref) => Random());

class RandomCharacterPage extends ConsumerStatefulWidget {
  const RandomCharacterPage({super.key});

  @override
  ConsumerState<RandomCharacterPage> createState() => _RandomCharacterPageState();
}

class _RandomCharacterPageState extends ConsumerState<RandomCharacterPage> {
  RandomRules _rules = const RandomRules();
  CreationDraft? _draft;
  Set<RandomLock> _locks = const {};

  void _roll() => setState(() {
        final keep = _draft;
        if (keep == null) _locks = _rules.locks;
        _draft = randomDraft(ref.read(creationCatalogProvider), ref.read(creationRandomProvider),
            mode: _rules.mode, keep: keep ?? _rules.keep, locks: _locks);
      });

  Future<void> _keep() async {
    if (!await replaceDraft(context, ref, _draft!.withStep(CreationStep.riepilogo.index)) || !mounted) return;
    context.push(AppRoutes.creationGuided);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = _draft;
    // Dal risultato "Indietro" torna alle regole.
    return PopScope(
      canPop: draft == null,
      onPopInvokedWithResult: (popped, _) => popped ? null : setState(() => _draft = null),
      child: CreationShell(
        title: l10n.creationMethodRandom,
        subtitle: draft == null ? l10n.creationRandomRules : l10n.creationRandomResult,
        onBack: draft == null ? () => context.pop() : () => setState(() => _draft = null),
        builder: (context) => [
          if (draft == null)
            RandomRulesView(rules: _rules, onChange: (r) => setState(() => _rules = r), onRoll: _roll)
          else
            RandomResultView(
              view: CreationView(draft, ref.watch(creationCatalogProvider)),
              locks: _locks,
              onLock: (l) => setState(() => _locks = _locks.contains(l) ? unlockWith(_locks, l) : lockWith(_locks, l)),
              onKeep: _keep,
              onRoll: _roll,
            ),
        ],
      ),
    );
  }
}
