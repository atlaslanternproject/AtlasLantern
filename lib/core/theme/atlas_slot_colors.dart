// Colore degli slot della MAGIA DEL PATTO (disegno "scheda-battaglia", 31/12/2026): viola, per
// distinguerli dagli altri slot, che usano il colore principale. Accanto c'è sempre scritto "Patto":
// il colore aiuta, non è l'unico segno. Se si legge poco: cambiare qui.
import 'package:flutter/painting.dart';

const Color _dark = Color(0xFFB57BF0);
const Color _light = Color(0xFF7038B8);

Color pactSlotColor({required bool light}) => light ? _light : _dark;
