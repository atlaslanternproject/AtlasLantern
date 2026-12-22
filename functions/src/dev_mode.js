// Funzione devModeCheck: la modalità sviluppatore si apre SOLO al proprietario.
// Controllo fatto qui sul server (non solo nell'app): email del token uguale a
// quella del progetto E verificata. Nessuna regola di Firestore coinvolta.
// Se cambia l'email del proprietario: cambiarla qui e in lib/core/config/dev_mode.dart.
const { onCall } = require('firebase-functions/v2/https');

const OWNER_EMAIL = 'atlaslanternproject@gmail.com';

function isOwner(token) {
  return !!token && token.email === OWNER_EMAIL && token.email_verified === true;
}

exports.devModeCheck = onCall(async (request) => ({ allowed: isOwner(request.auth?.token) }));
exports.isOwner = isOwner;
