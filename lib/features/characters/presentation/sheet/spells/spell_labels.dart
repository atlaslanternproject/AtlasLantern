// SCHEDA, MAGIA — le parole di un incantesimo (30/12/2026): etichetta e colore della provenienza
// (disegno "provenienza"), "3º livello, Reazione" e il nome di ciò che lo dà. UNICO posto.
// I colori sono token del tema, resi leggibili da sheet_colors.dart in ogni stile.
import 'package:flutter/widgets.dart';
import '../../../../../compendium/domain/compendium_entry.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../creation/domain/creation_catalog.dart';
import '../../../domain/sheet/sheet_spells.dart';
import '../sheet_colors.dart';

class SpellLabels {
  SpellLabels.of(BuildContext context, this.catalog)
      : l10n = context.l10n,
        p = context.atlas,
        lang = Localizations.localeOf(context).languageCode;

  final AppLocalizations l10n;
  final AtlasPalette p;
  final String lang;
  final CreationCatalog catalog;

  /// Nome della voce o del privilegio che dà l'incantesimo ('' se non si sa).
  String nameOf(SpellSource s) => catalog.byId[s.entryId]?.displayName(lang) ?? s.name[lang] ?? s.name['en'] ?? '';

  /// Etichetta: il nome della classe, altrimenti "Sottoclasse", "Specie", "Talento"…
  String chip(SpellSource s) => s.origin == SpellOrigin.classe && nameOf(s).isNotEmpty ? nameOf(s) : l10n.sheetSpellOrigin(s.origin.name);

  Color color(SpellOrigin o) => sheetReadable(
      p,
      switch (o) {
        SpellOrigin.classe => p.primary,
        SpellOrigin.sottoclasse => p.gold,
        SpellOrigin.specie => p.error,
        SpellOrigin.aggiunto => p.textSecondary,
        SpellOrigin.supplica || SpellOrigin.privilegio || SpellOrigin.talento => p.success,
      });

  String level(SheetSpell s) => switch (s.level) { null => '', 0 => l10n.compCantrip, final n => l10n.sheetSpellLevel(n) };

  /// "Azione", "Reazione" oppure il tempo scritto nella voce ("10 minuti").
  String castingTime(CompendiumEntry e) => switch (e.data['castingTime']) {
        'action' => l10n.compActionAction,
        'bonusAction' => l10n.compActionBonus,
        'reaction' => l10n.compActionReaction,
        final other => '${_header(e) ?? other ?? ''}',
      };

  /// Tempo di lancio già in italiano nei dati (null in inglese o se non c'è).
  Object? _header(CompendiumEntry e) => switch (e.data['headerIt']) { final Map h when lang == 'it' => h['castingTime'], _ => null };

  /// "1º livello, Azione, Iniziato alla magia": il nome solo quando l'etichetta non lo dice già.
  String detail(SheetSpell s) => [
        level(s),
        if (s.entry case final e?) castingTime(e),
        for (final x in s.sources)
          if (x.origin != SpellOrigin.classe) nameOf(x),
      ].where((t) => t.isNotEmpty).join(', ');

  /// In ordine di livello e poi di nome; in fondo le voci che non si vedono.
  List<SheetSpell> sorted(Iterable<SheetSpell> l) => [...l]..sort((a, b) {
      final byLevel = (a.level ?? 10).compareTo(b.level ?? 10);
      return byLevel != 0 ? byLevel : name(a).toLowerCase().compareTo(name(b).toLowerCase());
    });

  String name(SheetSpell s) => s.entry?.displayName(lang) ?? l10n.sheetSpellGone;
}
