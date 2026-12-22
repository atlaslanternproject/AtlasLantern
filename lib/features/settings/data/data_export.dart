// "Esporta i miei dati" (Dati e privacy, 03/12/2026): un file JSON leggibile con
// - account: email, verifica, metodi di accesso, date (da Firebase Authentication);
// - profilo: il documento players/{uid} (1 lettura, solo quando si preme il pulsante);
// - personaggi (F5.2): i documenti players/{uid}/characters, così come sono salvati
//   (solo con le regole F5.2 pubblicate: FeatureFlags.characterRulesPublished);
// - dispositivo: tutte le preferenze salvate qui (aspetto, lingua, gameplay,
//   notifiche, storico dei tiri...).
// Mai segreti: niente token o password (Firebase non li dà comunque).
// buildDataExport è pura (coperta da test); collectDataExport legge i dati.
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/config/feature_flags.dart';
import '../../characters/data/character_repository.dart';

/// Nome del file (con la data, es. atlaslantern-dati-2026-12-03.json).
String dataExportFileName(DateTime now) =>
    'atlaslantern-dati-${now.toIso8601String().substring(0, 10)}.json';

String buildDataExport({
  required DateTime now,
  required String appVersion,
  Map<String, Object?>? account,
  Map<String, Object?>? profile,
  List<Map<String, Object?>> characters = const [],
  required Map<String, Object?> device,
}) {
  Object? clean(Object? v) => switch (v) {
        Timestamp t => t.toDate().toUtc().toIso8601String(),
        DateTime d => d.toUtc().toIso8601String(),
        Map m => {for (final e in m.entries) '${e.key}': clean(e.value)},
        List l => [for (final x in l) clean(x)],
        String s => _maybeJson(s),
        _ => v,
      };
  return const JsonEncoder.withIndent('  ').convert({
    'app': 'AtlasLantern',
    'appVersion': appVersion,
    'exportedAt': now.toUtc().toIso8601String(),
    'account': clean(account),
    'profile': clean(profile),
    'characters': clean(characters),
    'device': clean(device),
  });
}

/// Le preferenze sono salvate come testo JSON: nel file si mostrano già "aperte".
Object? _maybeJson(String s) {
  if (!(s.startsWith('{') || s.startsWith('['))) return s;
  try {
    return jsonDecode(s);
  } on FormatException {
    return s;
  }
}

Future<String> collectDataExport({
  required FirebaseAuth auth,
  required FirebaseFirestore firestore,
  required String appVersion,
}) async {
  final user = auth.currentUser;
  Map<String, Object?>? profile;
  var characters = <Map<String, Object?>>[];
  if (user != null) {
    profile = (await firestore.collection('players').doc(user.uid).get()).data();
    if (FeatureFlags.characterRulesPublished) {
      characters = await CharacterRepository(firestore).exportAll(user.uid);
    }
  }
  final prefs = await SharedPreferences.getInstance();
  return buildDataExport(
    now: DateTime.now(),
    appVersion: appVersion,
    account: user == null
        ? null
        : {
            'uid': user.uid,
            'email': user.email,
            'emailVerified': user.emailVerified,
            'signInMethods': [for (final p in user.providerData) p.providerId],
            'createdAt': user.metadata.creationTime,
            'lastSignInAt': user.metadata.lastSignInTime,
          },
    profile: profile,
    characters: characters,
    device: {for (final k in prefs.getKeys()) k: prefs.get(k)},
  );
}
