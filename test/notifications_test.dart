// Impostazioni > Notifiche (03/12/2026): regola dell'avviso "nuova versione"
// (solo se la build pubblicata è più nuova) e scelte salvate con i predefiniti.
import 'package:atlaslantern_flutter/core/update/update_notice.dart';
import 'package:atlaslantern_flutter/features/settings/domain/notification_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('avviso solo con una build pubblicata più nuova', () {
    expect(decideUpdate(current: 40, deployed: 41), isTrue);
    expect(decideUpdate(current: 41, deployed: 41), isFalse);
    expect(decideUpdate(current: 42, deployed: 41), isFalse);
    expect(decideUpdate(current: 40, deployed: null), isFalse); // sito non raggiungibile
    expect(decideUpdate(current: null, deployed: 41), isFalse);
  });

  test('scelte: predefinite accese, valori sbagliati → predefiniti', () {
    const d = NotificationSettings();
    expect(d.whatsNew, isTrue);
    expect(d.updateNotice, isTrue);
    expect(NotificationSettings.fromMap({'whatsNew': 'no'}), d);
    final off = d.copyWith(whatsNew: false, updateNotice: false);
    expect(NotificationSettings.fromMap(off.toMap()), off);
  });
}
