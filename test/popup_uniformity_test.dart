// Controllo di uniformità (02/12/2026): tutti i pop-up passano dal componente unico
// lib/core/widgets/feedback/atlas_popup.dart (card al centro). Niente barre dal basso
// (SnackBar) né dialoghi fatti a mano (AlertDialog / showDialog) altrove.
// Se fallisce: usare showAtlasMessage / showAtlasConfirm / showAtlasPopup.
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pop-up solo dal componente unico', () {
    const allowed = [
      'lib/core/widgets/feedback/atlas_popup.dart',
      'dice_selector_dialog.dart', // mai usato: Riordino dadi
    ];
    final bad = RegExp(r'SnackBar\(|showSnackBar|AlertDialog\(|showDialog[<(]');
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final path = f.path.replaceAll('\\', '/');
      if (!path.endsWith('.dart') || allowed.any(path.contains)) continue;
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (bad.hasMatch(lines[i])) offenders.add('$path:${i + 1}');
      }
    }
    expect(offenders, isEmpty);
  });
}
