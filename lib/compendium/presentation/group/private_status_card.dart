// LISTA DEL GRUPPO — card "Contenuti privati su questo dispositivo" (30/12/2026): esito
// dell'ultimo controllo del pacchetto privato in parole semplici (con l'ora), voci caricate
// per pacchetto e il pulsante "Controlla ora", che salta il limite di un giorno. Componenti
// esistenti (AtlasCard, pulsante alto 48 px); nessun nome di voce, solo tipi e numeri.
// Se l'esito non si aggiorna: compendium_providers.dart (privateStatusProvider, checkPrivateNow).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/cards/atlas_card.dart';
import '../../../features/settings/provider/regional_provider.dart';
import '../../data/private_sync_status.dart';
import '../../domain/compendium_entry.dart';
import '../../providers/compendium_providers.dart';

class PrivateStatusCard extends ConsumerStatefulWidget {
  const PrivateStatusCard({super.key});

  @override
  ConsumerState<PrivateStatusCard> createState() => _PrivateStatusCardState();
}

class _PrivateStatusCardState extends ConsumerState<PrivateStatusCard> {
  bool _busy = false;

  Future<void> _check() async {
    setState(() => _busy = true);
    try {
      await checkPrivateNow(ref);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = ref.watch(privateStatusProvider);
    final formats = ref.watch(atlasFormatsProvider);
    final packs = [
      for (final p in ref.watch(compendiumProvider).value?.packs ?? const [])
        if (p.source == EntrySource.privato && p.entries.isNotEmpty) p,
    ];
    final body = AtlasText.body.copyWith(color: context.atlas.textPrimary);
    final muted = AtlasText.body.copyWith(color: context.atlas.textMuted);
    final bad = status.outcome != PrivateOutcome.success && status.outcome != PrivateOutcome.never;
    return AtlasCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l10n.privateStatusTitle, style: AtlasText.sectionTitle.copyWith(color: context.atlas.textPrimary)),
        const SizedBox(height: AtlasSpacing.sm),
        Text(l10n.privateOutcome(status.outcome.name, status.entries), key: const Key('private-status-outcome'),
            style: body.copyWith(color: bad ? context.atlas.warning : null)),
        if (status.at case final at?) Text(l10n.privateStatusWhen(formats.dateTime(at)), style: muted),
        const SizedBox(height: AtlasSpacing.sm),
        if (packs.isEmpty) Text(l10n.privateStatusNoPacks, style: muted),
        for (final p in packs) Text(l10n.privateStatusPack(l10n.compTypeName(p.entries.first.type), p.entries.length), style: body),
        const SizedBox(height: AtlasSpacing.sm),
        Align(
          alignment: Alignment.centerLeft,
          child: ElevatedButton(
            key: const Key('private-check-now'),
            style: ElevatedButton.styleFrom(minimumSize: const Size(0, AtlasLayout.minTouchTarget)),
            onPressed: _busy ? null : _check,
            child: Text(_busy ? l10n.privateStatusChecking : l10n.privateStatusCheckNow),
          ),
        ),
      ]),
    );
  }
}
