// Controllo di uniformità (sotto-passo 9): nessun testo a schermo scritto a mano
// nel codice; i testi stanno in lib/l10n/app_en.arb e app_it.arb (CLAUDE.md regola 3).
// Se fallisce: spostare il testo indicato nei file di traduzione e usare context.l10n.
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('nessun testo a schermo scritto a mano', () {
    // Eccezioni: testi generati, 2 file dei dadi mai usati (Riordino dadi),
    // il nome dell'app (marchio) nel titolo della scheda.
    const allowed = [
      'lib/l10n/',
      'dice_selector_dialog.dart',
      'dice_mode_extension.dart',
    ];
    final literal = RegExp(
      r'''(Text\(|text:|hintText:|label:|tooltip:|title:|subtitle:|content:)\s*(const\s+)?(Text\()?['"][^'"$]*[A-Za-zÀ-ú]{2,}''',
    );
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final path = f.path.replaceAll('\\', '/');
      if (!path.endsWith('.dart') || allowed.any(path.contains)) continue;
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (line.contains("title: 'AtlasLantern'")) continue;
        if (literal.hasMatch(line)) offenders.add('$path:${i + 1}');
      }
    }
    expect(offenders, isEmpty);
  });
}
