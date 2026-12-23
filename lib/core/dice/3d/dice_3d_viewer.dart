// Visualizzatore 3D di un dado (.glb) con model_viewer_plus.
// Modifiche del 01/12/2026 (eccezioni approvate sul modulo dadi), solo per il web:
// percorso dei file e niente "manina" di suggerimento. 03/12/2026 (richiesta del
// proprietario, Gameplay): autoRotate rispettato per l'animazione 3D del tiro.
// 23/12/2026 (prima apertura, ok del proprietario solo per questo): lo script del visore
// si scarica quando compare il primo dado 3D, non più all'apertura del sito
// (model_viewer_script.dart). Aspetto e funzionamento invariati.
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'model_viewer_script.dart';
class Dice3DViewer extends StatelessWidget {
  const Dice3DViewer({
    super.key,
    required this.assetPath,
    this.size = 180,
    this.autoRotate = false,
    this.cameraControls = false,
  });
  final String assetPath;
  final double size;
  final bool autoRotate;
  final bool cameraControls;
  @override
  Widget build(BuildContext context) {
    ensureModelViewerScript(); // solo sul sito, una volta sola
    return SizedBox(
      width: size,
      height: size,
      child: ModelViewer(
        // Sul web gli asset sono pubblicati sotto "assets/" (es. assets/assets/models/dice/d4.glb).
        // Su telefono il percorso resta quello del pacchetto (invariato).
        // Se i dadi non si vedono sul web: aprire l'indirizzo del .glb e controllare che risponda.
        src: kIsWeb ? 'assets/$assetPath' : assetPath,
        alt: context.l10n.diceModelAlt,
        backgroundColor: Colors.transparent,
        ar: false,
        // 03/12/2026: rispetta [autoRotate] (lancio 3D nel risultato del tiro);
        // gli altri usi passano false come prima.
        autoRotate: autoRotate,
        cameraControls: true,
        cameraOrbit: "45deg 60deg auto",
        cameraTarget: "0m 0m 0m",
        fieldOfView: "30deg",
        exposure: 1.4,
        shadowIntensity: 1.0,
        // Solo web: niente "manina" che invita a ruotare (nel carosello web il dado
        // non riceve tocchi, vedi dice_selector_page.dart). Telefono: null = come prima.
        interactionPrompt: kIsWeb ? InteractionPrompt.none : null,
        disableZoom: true,
      ),
    );
  }
}