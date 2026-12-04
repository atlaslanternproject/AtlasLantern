// Funzione cleanupDeletedUser: quando un account viene eliminato, toglie anche il
// suo collegamento Discord (discordLinks). Profilo, username e ritratto li
// cancella già l'app durante l'eliminazione (auth_controller.dart).
const functions = require('firebase-functions/v1');
const admin = require('firebase-admin');

exports.cleanupDeletedUser = functions
  .region('europe-west1')
  .runWith({ maxInstances: 2 }) // stesso limite delle altre funzioni
  .auth.user()
  .onDelete(async (user) => {
    const links = await admin.firestore().collection('discordLinks').where('uid', '==', user.uid).get();
    await Promise.all(links.docs.map((d) => d.ref.delete()));
  });
