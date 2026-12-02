// Pagina context.l10n.diceChooseTitle: carosello dei dadi 3D.
// Modifica del 01/12/2026 (eccezione approvata sul modulo dadi): solo il web
// (scorrimento col mouse e trascinamento non catturato dal 3D). Telefono invariato.
// Misure adattive (tablet/computer) e dado di partenza: dice_carousel_layout.dart.
// Il resto si sistema nel passo "Riordino dadi".
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../theme/atlas_palette.dart';
import '../dice_type.dart';
import 'dice_carousel_layout.dart';
import '../widgets/dice_visual.dart';
import '../dice_picker.dart';

class DiceSelectorPage extends StatefulWidget {
  const DiceSelectorPage({
    super.key,
    required this.initialDice,
    required this.onSelected,
  });
  final DiceType initialDice;
  final Function(DiceType) onSelected;
  @override
  State<DiceSelectorPage> createState() => _DiceSelectorPageState();
}

class _DiceSelectorPageState extends State<DiceSelectorPage> {
  late PageController controller;
  static const int _loopCount = 10000;
  late int index;
  bool isDiceAvailable(DiceType type) {
    switch (type) {
      case DiceType.d4:
      case DiceType.d6:
      case DiceType.d8:
      case DiceType.d10:
      case DiceType.d12:
      case DiceType.d20:
        return true;
      case DiceType.d3:
      case DiceType.d100:
        return false;
    }
  }

  DiceType getDiceAt(int page) {
    return DicePicker.all[page % DicePicker.all.length];
  }

  @override
  void initState() {
    super.initState();
    // Pagina che mostra proprio il dado richiesto (prima si apriva su un dado sbagliato).
    index = diceCarouselStartPage(
      dice: widget.initialDice,
      all: DicePicker.all,
      loopCount: _loopCount,
    );
    controller = PageController(
      initialPage: index,
      viewportFraction: DiceCarouselLayout.phoneFraction,
    );
  }

  /// Il PageController non può cambiare la parte di larghezza per dado:
  /// se cambia (finestra allargata/stretta) se ne crea uno nuovo sullo stesso dado.
  PageController _controllerFor(double fraction) {
    if (controller.viewportFraction == fraction) return controller;
    final old = controller;
    controller = PageController(initialPage: index, viewportFraction: fraction);
    // Il vecchio si chiude dopo che il nuovo è al suo posto.
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    return controller;
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  /// Solo web: Flutter di base non fa scorrere col mouse; qui sì.
  /// Sul telefono restituisce il carosello così com'è (nessun cambiamento).
  Widget _webScroll(BuildContext context, Widget child) {
    if (!kIsWeb) return child;
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(
        context,
      ).copyWith(dragDevices: PointerDeviceKind.values.toSet()),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentDice = getDiceAt(index);
    return Scaffold(
      backgroundColor: context.atlas.diceStage,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 30),
            Text(
              context.l10n.diceChooseTitle,
              style: TextStyle(
                color: context.atlas.textPrimary,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 50),
            Expanded(
              // Misure in base allo spazio disponibile (telefono: come prima).
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final layout = DiceCarouselLayout.forSize(
                    constraints.maxWidth,
                    constraints.maxHeight,
                  );
                  return _webScroll(
                    context,
                    PageView.builder(
                      controller: _controllerFor(layout.viewportFraction),
                      itemCount: _loopCount,
                      onPageChanged: (value) {
                        setState(() {
                          index = value;
                        });
                      },
                      itemBuilder: (context, i) {
                        final dice = getDiceAt(i);
                        final selected = i == index;
                        return AnimatedScale(
                          scale: selected
                              ? DiceCarouselLayout.selectedScale
                              : .75,
                          duration: const Duration(milliseconds: 250),
                          child: Opacity(
                            opacity: selected ? 1 : .45,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Sul web il visualizzatore 3D "prende" il trascinamento
                                // e il carosello non scorre: qui il dado non riceve tocchi.
                                IgnorePointer(
                                  ignoring: kIsWeb,
                                  child: DiceVisual(
                                    type: dice,
                                    size: layout.diceSize,
                                    selected: selected,
                                  ),
                                ),
                                if (!isDiceAvailable(dice))
                                  Container(
                                    width: layout.diceSize,
                                    height: layout.diceSize,
                                    decoration: BoxDecoration(
                                      color: context.atlas.scrim,
                                      borderRadius: BorderRadius.circular(28),
                                    ),
                                    child: Icon(
                                      Icons.lock_outline,
                                      color: context.atlas.gold,
                                      size: 40,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            Text(
              currentDice.name.toUpperCase(),
              style: TextStyle(
                color: context.atlas.gold,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                if (!isDiceAvailable(currentDice)) {
                  return;
                }
                widget.onSelected(currentDice);
                Navigator.pop(context);
              },
              child: Text(context.l10n.commonConfirm),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
