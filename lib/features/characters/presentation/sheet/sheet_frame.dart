// SCHEDA — la cornice (disegni 04_taverna, 30/12/2026). Telefono e tablet: linguette ferme in alto
// e sotto il contenuto che scorre. Computer: a sinistra la colonna sempre in vista (ritratto,
// numeri, riposi), a destra linguette e contenuto; le due colonne scorrono da sole.
// Con il testo molto grande su un telefono stretto le linguette scorrono con il contenuto, così
// resta spazio per leggere.
import 'package:flutter/material.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/layout/atlas_page_inset.dart';
import '../../../../core/widgets/layout/atlas_page_list.dart';
import 'sheet_tabs.dart';

class SheetFrame extends StatelessWidget {
  const SheetFrame({super.key, required this.tab, required this.page, required this.onTab, required this.notices, required this.side, required this.content});

  final SheetTab tab;

  /// Nome della pagina aperta: quando cambia si riparte dall'inizio.
  final String page;
  final ValueChanged<SheetTab> onTab;

  /// Avvisi sopra tutto (modifiche non salvate, versione più nuova).
  final List<Widget> notices;

  /// Colonna di sinistra, solo sul computer.
  final List<Widget> side;

  /// Contenuto della linguetta aperta.
  final List<Widget> content;

  static bool isWide(BuildContext context) => AtlasLayout.formFactor(MediaQuery.sizeOf(context).width) == AtlasFormFactor.computer;

  @override
  Widget build(BuildContext context) {
    final inset = AtlasPageInset.of(context);
    final tabs = SheetTabs(selected: tab, onChanged: onTab);
    // La chiave riporta in cima quando si cambia linguetta.
    final key = PageStorageKey('sheet-list-$page');
    if (!isWide(context)) {
      if (AtlasLayout.isCramped(MediaQuery.sizeOf(context).width, MediaQuery.textScalerOf(context).scale(1))) {
        return AtlasPageList(key: key, children: [tabs, ...notices, ...content]);
      }
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(padding: EdgeInsets.fromLTRB(inset, 0, inset, AtlasSpacing.sm), child: tabs),
        Expanded(child: AtlasPageList(key: key, children: [...notices, ...content])),
      ]);
    }
    Widget column(Key? key, List<Widget> children) => AtlasPageInset(inset: 0, child: AtlasPageList(key: key, children: children));
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset),
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(width: AtlasLayout.sheetSideWidth, child: column(const Key('sheet-side'), side)),
        const SizedBox(width: AtlasSpacing.lg),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            tabs,
            const SizedBox(height: AtlasSpacing.md),
            Expanded(child: column(key, [...notices, ...content])),
          ]),
        ),
      ]),
    );
  }
}
