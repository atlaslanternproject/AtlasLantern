// MODALITÀ SVILUPPATORE — pagina "COSA MANCA" (29/12/2026, Parte 9): conta da sola, per ogni
// capitolo, le sei condizioni del "100%" (domain/completeness.dart) con il numero che manca e
// l'elenco delle voci; sotto, le regole che nessuna schermata usa ancora (tool/rules_usage.dart)
// e, a parte, le regole senza testo inglese. Solo lettura: non cambia niente.
// Ogni capitolo è una tendina comune (AtlasFoldRow); colori, spazi e testi dal tema e dalle
// traduzioni. Se un numero sembra sbagliato: il calcolo è in completeness.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_routes.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/cards/atlas_card.dart';
import '../../../core/widgets/cards/atlas_fold_row.dart';
import '../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../core/widgets/layout/atlas_page_inset.dart';
import '../../../l10n/app_localizations.dart';
import '../../domain/compendium_entry.dart';
import '../../domain/completeness.dart';
import '../../providers/compendium_providers.dart';
import '../../providers/missing_providers.dart';

/// Nome della condizione.
String needName(AppLocalizations l10n, Need n) => switch (n) {
      Need.text => l10n.devNeedText,
      Need.data => l10n.devNeedData,
      Need.icon => l10n.devNeedIcon,
      Need.links => l10n.devNeedLinks,
      Need.search => l10n.devNeedSearch,
      Need.approved => l10n.devNeedApproved,
    };

/// Nome del capitolo (categoria della Biblioteca o capitolo in più).
String chapterName(AppLocalizations l10n, String c) => switch (c) {
      'subclasses' => l10n.devChapterSubclasses,
      'spellRolls' => l10n.devChapterSpellRolls,
      'other' => l10n.devChapterOther,
      _ => l10n.compCategoryName(c),
    };

class MissingPage extends ConsumerWidget {
  const MissingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final lang = Localizations.localeOf(context).languageCode;
    final body = AtlasText.body.copyWith(color: p.textPrimary);
    final bold = body.copyWith(fontWeight: FontWeight.bold);
    final report = ref.watch(missingReportProvider);
    final usage = ref.watch(rulesUsageProvider).value ?? const <String, bool>{};
    final byId = ref.watch(compendiumProvider).value?.byId ?? const <String, CompendiumEntry>{};
    String label(String id) => '$id ${byId[id]?.displayName(lang) ?? ''}'.trim();
    Widget list(List<String> lines) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final t in lines) Padding(padding: const EdgeInsets.only(bottom: AtlasSpacing.xs), child: Text(t, style: body)),
        ]);
    final heading = AtlasText.sectionTitle.copyWith(color: context.atlas.textPrimary);
    List<Widget> content(CompletenessReport r) {
      final total = r.chapters.fold(0, (s, c) => s + c.total);
      final done = r.chapters.fold(0, (s, c) => s + c.complete);
      final unused = [for (final MapEntry(:key, :value) in usage.entries) if (!value) key]..sort();
      return [
        AtlasCard(child: Text(l10n.devMissingTotal(done, total), key: const Key('missing-total'), style: bold)),
        // 30/12/2026: prima ciò che manca davvero, poi gli avvisi che non bloccano il 100%.
        Text(l10n.devMissingReal, key: const Key('missing-real'), style: heading),
        for (final c in r.chapters)
          AtlasFoldRow(
            key: Key('missing-${c.chapter}'),
            title: '${chapterName(l10n, c.chapter)} · ${l10n.devMissingChapter(c.complete, c.total)}',
            preview: c.gaps.isEmpty
                ? l10n.devMissingNone
                : l10n.devMissingLacks(
                    [for (final n in Need.values) if (c.missing(n) > 0) '${needName(l10n, n)} ${c.missing(n)}'].join(' · ')),
            child: c.gaps.isEmpty
                ? Text(l10n.devMissingNone, style: body)
                : list([
                    for (final g in c.gaps)
                      '${label(g.entry.id)} — ${l10n.devMissingLacks([for (final n in g.missing) needName(l10n, n)].join(', '))}',
                  ]),
          ),
        Text(l10n.devMissingLater, key: const Key('missing-later'), style: heading),
        AtlasFoldRow(
          key: const Key('missing-rules-unused'),
          title: l10n.devRulesUnused,
          preview: l10n.devRulesUnusedHint(unused.length, usage.length),
          child: list([for (final id in unused) label(id)]),
        ),
        AtlasFoldRow(
          key: const Key('missing-rules-english'),
          title: l10n.devRulesNoEnglish,
          preview: l10n.devRulesNoEnglishHint(r.rulesWithoutEnglish.length),
          child: list([for (final id in r.rulesWithoutEnglish) label(id)]),
        ),
      ];
    }

    return AtlasFixedHeaderPage(
      title: l10n.devMissing,
      subtitle: l10n.devMissingSubtitle,
      onBack: () => context.canPop() ? context.pop() : context.go(AppRoutes.developer),
      body: Builder(
        builder: (context) => ListView(
          padding: EdgeInsets.symmetric(horizontal: AtlasPageInset.of(context), vertical: AtlasSpacing.sm),
          children: [
            for (final w in report.when(
              data: content,
              loading: () => [const Center(child: CircularProgressIndicator())],
              error: (_, _) => [AtlasErrorBox(message: l10n.reviewLoadError, lucien: true)],
            ))
              Padding(padding: const EdgeInsets.only(bottom: AtlasSpacing.sm), child: w),
          ],
        ),
      ),
    );
  }
}
