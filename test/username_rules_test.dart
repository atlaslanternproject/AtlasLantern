// Test delle regole dell'username (3–20 caratteri, lettere/numeri/_, maiuscole = minuscole).
// Se un test fallisce: controllare lib/features/profile/domain/username_rules.dart
// e che firestore.rules usi gli stessi limiti.
import 'package:atlaslantern_flutter/features/profile/domain/username_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UsernameRules.check', () {
    test('accetta nomi validi', () {
      expect(UsernameRules.check('abc'), isNull);
      expect(UsernameRules.check('Mario_99'), isNull);
      expect(UsernameRules.check('a' * 20), isNull);
      expect(UsernameRules.check('  Mario  '), isNull); // spazi esterni tolti
    });

    test('rifiuta nomi troppo corti o troppo lunghi', () {
      expect(UsernameRules.check(''), UsernameError.tooShort);
      expect(UsernameRules.check('ab'), UsernameError.tooShort);
      expect(UsernameRules.check('a' * 21), UsernameError.tooLong);
    });

    test('rifiuta caratteri non ammessi', () {
      for (final name in ['mario rossi', 'niccolò', 'mario-99', 'ma.rio', 'mario@x']) {
        expect(UsernameRules.check(name), UsernameError.invalidCharacters,
            reason: name);
      }
    });
  });

  test('normalize: maiuscole e minuscole valgono uguali', () {
    expect(UsernameRules.normalize(' Mario_99 '), 'mario_99');
    expect(UsernameRules.normalize('MARIO'), UsernameRules.normalize('mario'));
  });
}
