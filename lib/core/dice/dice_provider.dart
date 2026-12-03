// Fornitore (Riverpod) del servizio di tiro dei dadi.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dice_service.dart';
final diceServiceProvider =
    Provider<DiceService>((ref) {
  return DiceService();
});