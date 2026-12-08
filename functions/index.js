// Funzioni sul server di Atlas (Cloud Functions, regione europe-west1 = dati in UE).
// Pubblicazione SOLO con l'ok del proprietario: firebase deploy --only functions
// Costi e limiti: docs/audit/COSTI.md. Massimo 2 istanze per funzione (niente
// sorprese in bolletta se qualcuno le chiama di continuo).
// - discordAuth: accesso / collegamento / scollegamento di Discord (src/discord.js);
// - revokeSessions: "Esci da tutti i dispositivi" (src/sessions.js);
// - devModeCheck: la modalità sviluppatore è del proprietario? (src/dev_mode.js);
// - cleanupDeletedUser: all'eliminazione dell'account toglie il collegamento Discord
//   e il posto nella lista del gruppo;
// - groupMembers: lista del gruppo per il pacchetto privato del compendio, solo il
//   proprietario (src/group.js; 08/12/2026, NON ancora pubblicata).
const { setGlobalOptions } = require('firebase-functions/v2');
const admin = require('firebase-admin');

setGlobalOptions({ region: 'europe-west1', maxInstances: 2 });
admin.initializeApp();

exports.discordAuth = require('./src/discord').discordAuth;
exports.revokeSessions = require('./src/sessions').revokeSessions;
exports.devModeCheck = require('./src/dev_mode').devModeCheck;
exports.cleanupDeletedUser = require('./src/cleanup').cleanupDeletedUser;
exports.groupMembers = require('./src/group').groupMembers;
