// Funzione groupMembers: la LISTA DEL GRUPPO (Questionario 9, 08/12/2026).
// Chi è nella lista può scaricare il pacchetto privato del compendio (storage.rules).
// SOLO il proprietario (stesso controllo della modalità sviluppatore: isOwner) può
// vedere, aggiungere (per username) e togliere persone. Una chiamata per pulsante,
// mai in cicli. DA PUBBLICARE solo con l'ok del proprietario (insieme alle regole).
// Dati: groupMembers/{uid} = { username, addedAt } (nessuna email, nessun altro dato).
const { onCall, HttpsError } = require('firebase-functions/v2/https');
const admin = require('firebase-admin');
const { isOwner } = require('./dev_mode');
const { decideGroupAction } = require('./group_logic');

exports.groupMembers = onCall(async (request) => {
  if (!isOwner(request.auth?.token)) throw new HttpsError('permission-denied', 'not-owner');
  const db = admin.firestore();
  const action = decideGroupAction(request.data);
  if (action.error) throw new HttpsError('invalid-argument', action.error);

  if (action.type === 'add') {
    const name = await db.collection('usernames').doc(action.usernameLower).get();
    if (!name.exists) throw new HttpsError('not-found', 'username-not-found');
    const uid = name.data().uid;
    const player = await db.collection('players').doc(uid).get();
    await db.collection('groupMembers').doc(uid).set({
      username: player.exists ? player.data().username : action.usernameLower,
      addedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  } else if (action.type === 'remove') {
    await db.collection('groupMembers').doc(action.uid).delete();
  }
  const list = await db.collection('groupMembers').orderBy('username').get();
  return { members: list.docs.map((d) => ({ uid: d.id, username: d.data().username })) };
});
