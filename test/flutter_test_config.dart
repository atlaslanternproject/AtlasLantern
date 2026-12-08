// Impostazioni comuni a TUTTE le prove automatiche (Flutter legge questo file da solo).
// Scene degli stili ferme: un'animazione senza fine non lascerebbe mai "finire"
// pumpAndSettle. Nell'app le scene restano animate.
import 'dart:async';
import 'package:atlaslantern_flutter/core/widgets/layout/atlas_style_layer.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  atlasSceneAnimation = false;
  await testMain();
}
