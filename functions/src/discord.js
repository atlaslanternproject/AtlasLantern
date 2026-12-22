// Funzione discordAuth (chiamabile dall'app): mode = 'signin' | 'link' | 'unlink'.
// Collegamenti in Firestore: discordLinks/{discordId} = { uid, createdAt }.
// Le regole di Firestore chiudono già tutto ciò che non è elencato: l'app NON può
// leggere né scrivere discordLinks, solo questa funzione (Admin SDK).
// Stato visibile all'app: attributo "discord: true" nel token dell'utente.
// Decisioni in discord_logic.js; chiamate a Discord in discord_api.js.
const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { defineSecret } = require('firebase-functions/params');
const admin = require('firebase-admin');
const { decideSignIn, decideLink, decideUnlink } = require('./discord_logic');
const { exchangeCode, fetchDiscordUser } = require('./discord_api');

const discordSecret = defineSecret('DISCORD_CLIENT_SECRET');

async function setDiscordClaim(uid, on) {
  const user = await admin.auth().getUser(uid);
  const claims = { ...(user.customClaims || {}) };
  if (on) claims.discord = true;
  else delete claims.discord;
  await admin.auth().setCustomUserClaims(uid, claims);
}

async function uidForEmail(email) {
  if (!email) return null;
  try {
    return (await admin.auth().getUserByEmail(email)).uid;
  } catch (e) {
    if (e.code === 'auth/user-not-found') return null;
    throw e;
  }
}

exports.discordAuth = onCall({ secrets: [discordSecret] }, async (request) => {
  const mode = request.data?.mode;
  const callerUid = request.auth?.uid || null;
  const db = admin.firestore();

  if (mode === 'unlink') {
    const user = callerUid ? await admin.auth().getUser(callerUid) : null;
    const decision = decideUnlink({
      callerUid,
      otherMethods: user ? user.providerData.map((p) => p.providerId) : [],
    });
    if (decision.action === 'error') throw new HttpsError('failed-precondition', decision.code);
    const links = await db.collection('discordLinks').where('uid', '==', callerUid).get();
    await Promise.all(links.docs.map((d) => d.ref.delete()));
    await setDiscordClaim(callerUid, false);
    return { ok: true };
  }

  const code = request.data?.code;
  if (typeof code !== 'string' || code.length > 200) {
    throw new HttpsError('invalid-argument', 'bad-code');
  }
  let discordUser;
  try {
    discordUser = await fetchDiscordUser(await exchangeCode(code, discordSecret.value()));
  } catch (e) {
    console.warn('Discord non risponde:', e.message); // solo lo stato, niente dati
    throw new HttpsError('unavailable', 'discord-unavailable');
  }
  const linkRef = db.collection('discordLinks').doc(discordUser.id);
  const linkedUid = (await linkRef.get()).data()?.uid || null;

  if (mode === 'link') {
    const decision = decideLink({ callerUid, linkedUid });
    if (decision.action === 'error') throw new HttpsError('already-exists', decision.code);
    if (decision.action === 'link') {
      await linkRef.set({ uid: callerUid, createdAt: admin.firestore.FieldValue.serverTimestamp() });
      await setDiscordClaim(callerUid, true);
    }
    return { ok: true };
  }

  if (mode === 'signin') {
    const decision = decideSignIn({
      linkedUid,
      emailOwnerUid: linkedUid ? null : await uidForEmail(discordUser.email),
    });
    if (decision.action === 'error') throw new HttpsError('already-exists', decision.code);
    let uid = decision.uid;
    if (decision.action === 'create') {
      const created = await admin.auth().createUser({
        email: discordUser.email || undefined,
        emailVerified: discordUser.verified,
      });
      uid = created.uid;
      await linkRef.set({ uid, createdAt: admin.firestore.FieldValue.serverTimestamp() });
      await setDiscordClaim(uid, true);
    }
    return { token: await admin.auth().createCustomToken(uid) };
  }

  throw new HttpsError('invalid-argument', 'bad-mode');
});
