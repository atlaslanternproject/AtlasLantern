// Accesso con Google sul sito (correzione v0.19.1): fuori dal sito da telefono
// le opzioni di Firebase restano quelle di sempre e non si usa il reindirizzamento.
// Se fallisce: lib/features/auth/data/google_web_mode.dart.
import 'package:atlaslantern_flutter/features/auth/data/google_web_mode.dart';
import 'package:atlaslantern_flutter/firebase_options.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('app (non sito): nessun reindirizzamento, dominio di accesso invariato', () {
    expect(googleUsesRedirect, isFalse);
    const web = DefaultFirebaseOptions.web;
    expect(withSiteAuthDomain(web).authDomain, web.authDomain);
  });

  test('il dominio del sito fa da dominio di accesso', () {
    expect(siteAuthHosts, contains('atlaslantern.web.app'));
  });
}
