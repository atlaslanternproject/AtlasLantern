// Fornitore (Riverpod) del servizio di tiro dei dadi.
// Dadi: modulo da riordinare nel "Riordino dadi" (qui solo commenti).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dice_service.dart';
final diceServiceProvider =
    Provider<DiceService>((ref) {
  return DiceService();
});