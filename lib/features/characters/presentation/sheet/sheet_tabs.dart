// SCHEDA — le linguette (disegni 04_taverna, 30/12/2026): sul telefono riquadri uguali con l'icona
// sopra il nome, su tablet e computer icona e nome affiancati. Quella aperta è in oro.
// Per aggiungere una linguetta: una voce in SheetTab, il suo nome in sheetTabName (traduzioni) e
// il suo contenuto in character_sheet_page.dart.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import 'sheet_colors.dart';

enum SheetTab {
  scheda(AtlasIcons.navCharacters),
  magia(AtlasIcons.navCompendium),
  borsa(AtlasIcons.setInventory),
  privilegi(AtlasIcons.setAchievements),
  storia(AtlasIcons.setBio);

  const SheetTab(this.icon);
  final String icon;
}

/// Altezza di una linguetta sul telefono (icona sopra il nome).
const double _phoneHeight = 56;

class SheetTabs extends StatelessWidget {
  const SheetTabs({super.key, required this.selected, required this.onChanged});

  final SheetTab selected;
  final ValueChanged<SheetTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final phone = AtlasLayout.isPhone(context);
    return Row(key: const Key('sheet-tabs'), children: [
      for (final t in SheetTab.values) ...[
        if (t != SheetTab.values.first) SizedBox(width: phone ? AtlasSpacing.xs : AtlasSpacing.sm),
        Expanded(child: _Tab(tab: t, selected: t == selected, phone: phone, onTap: () => onChanged(t))),
      ],
    ]);
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.tab, required this.selected, required this.phone, required this.onTap});

  final SheetTab tab;
  final bool selected;
  final bool phone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final color = selected ? sheetGoldText(p) : p.textPrimary;
    final icon = AtlasIcon(tab.icon, size: phone ? 20 : 22, color: color);
    final label = Text(context.l10n.sheetTabName(tab.name),
        maxLines: 1, style: (phone ? AtlasText.subtitle : AtlasText.body).copyWith(color: color, fontWeight: FontWeight.w600, height: 1.2));
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? sheetGoldFill(p) : p.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.md), side: BorderSide(color: selected ? p.gold : p.border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('sheet-tab-${tab.name}'),
          onTap: onTap,
          child: SizedBox(
            height: phone ? _phoneHeight : AtlasLayout.minTouchTarget,
            child: Padding(
              padding: const EdgeInsets.all(AtlasSpacing.xs),
              // Il nome si rimpicciolisce se non ci sta (testo grande su telefono stretto).
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: phone
                    ? Column(mainAxisSize: MainAxisSize.min, children: [icon, const SizedBox(height: AtlasSpacing.xs), label])
                    : Row(children: [icon, const SizedBox(width: AtlasSpacing.sm), label]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
