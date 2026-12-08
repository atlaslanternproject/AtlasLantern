// "Prova icone e contrasti" (modalità sviluppatore, 08/12/2026 sera): con lo stile e
// il tema ATTUALI mostra una card normale e una selezionata (titolo + descrizione),
// i 4 colori con un significato sul fondo e su una card, e un campione di icone
// degli incantesimi, degli elementi di gioco, delle condizioni (dal compendio) e
// dell'interfaccia. Serve per
// controllare a occhio cambiando stile in Aspetto. Solo esempi: nessun dato salvato.
// Per cambiare il campione di icone: le liste _spells, _items e _ui qui sotto.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../compendium/domain/compendium_entry.dart';
import '../../../../compendium/presentation/entry_icon.dart';
import '../../../../compendium/providers/compendium_providers.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/cards/atlas_card.dart';
import '../../../../core/widgets/cards/atlas_choice_card.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../core/widgets/icons/item_icon.dart';
import '../../../../core/widgets/icons/spell_icon.dart';
import '../../provider/dev_mode_provider.dart';
import '../widgets/settings_subpage.dart';

const _spells = ['CAN001', 'CAN012', 'CAN025', 'SPL001', 'SPL040', 'SPL090', 'SPL150', 'SPL210', 'SPL280', 'SPL357'];
const _items = ['ABL001', 'ARM001', 'AST001', 'BCK001', 'CLS001', 'OBJ001', 'SMG001', 'SPC001', 'TLN001', 'WPN001'];
const _ui = [
  AtlasIcons.navHome,
  AtlasIcons.navCharacters,
  AtlasIcons.navCampaigns,
  AtlasIcons.navCompendium,
  AtlasIcons.navSettings,
  AtlasIcons.setAppearance,
  AtlasIcons.setGameplay,
  AtlasIcons.setAccessibility,
];

/// Misura delle icone del campione.
const double _icon = 40;

class DevContrastPage extends ConsumerWidget {
  const DevContrastPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    if (!ref.watch(devModeProvider).enabled) {
      return SettingsSubpage(title: l10n.devContrast, subtitle: l10n.devModeOff, children: const []);
    }
    final lang = Localizations.localeOf(context).languageCode;
    final conditions = (ref.watch(compendiumProvider).value?.byId.values ?? const <CompendiumEntry>[])
        .where((e) => e.type == 'condition')
        .toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    Widget title(String t) => Text(t, style: AtlasText.sectionTitle.copyWith(color: p.textPrimary));
    Widget meanings() => Wrap(spacing: AtlasSpacing.md, runSpacing: AtlasSpacing.sm, children: [
          for (final (text, color) in [
            (l10n.devContrastSuccess, p.success),
            (l10n.devContrastError, p.error),
            (l10n.devContrastWarning, p.warning),
            (l10n.devContrastGold, p.gold),
          ])
            Text(text, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ]);
    Widget grid(List<Widget> icons) =>
        AtlasCard(child: Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.sm, children: icons));
    return SettingsSubpage(
      title: l10n.devContrast,
      subtitle: l10n.devContrastSubtitle,
      children: [
        title(l10n.devContrastCards),
        AtlasChoiceCard(
            title: l10n.devContrastCardTitle, description: l10n.devContrastCardBody, selected: false, onTap: () {}),
        AtlasChoiceCard(
            title: l10n.devContrastCardSelected, description: l10n.devContrastCardBody, selected: true, onTap: () {}),
        title(l10n.devContrastMeanings),
        meanings(),
        AtlasCard(child: meanings()),
        title(l10n.devContrastSpells),
        grid([for (final id in _spells) SpellIcon(spellId: id, size: _icon)]),
        title(l10n.devContrastItems),
        grid([for (final id in _items) ItemIcon(itemId: id, size: _icon)]),
        // Condizioni: dal pacchetto del compendio (icona = ID della voce, entry_icon.dart).
        title(l10n.devContrastConditions),
        grid([
          for (final e in conditions)
            EntryIcon(entry: e, size: _icon, semanticLabel: e.displayName(lang)),
        ]),
        title(l10n.devContrastUi),
        grid([for (final a in _ui) AtlasIcon(a, color: p.primary, size: _icon)]),
      ],
    );
  }
}
