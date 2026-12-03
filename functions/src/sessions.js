// Funzione revokeSessions: "Esci da tutti i dispositivi".
// Annulla tutti gli accessi dell'utente che la chiama (telefoni, tablet, computer):
// entro un'ora al massimo ogni dispositivo dovrà rientrare. L'app poi esce anche qui.
const { onCall, HttpsError } = require('firebase-functions/v2/https');
const admin = require('firebase-admin');

exports.revokeSessions = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'sign-in-required');
  await admin.auth().revokeRefreshTokens(uid);
  return { ok: true };
});
