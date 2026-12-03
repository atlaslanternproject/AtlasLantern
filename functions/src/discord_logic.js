// Decisioni dell'accesso con Discord, SENZA rete né database (testate in
// test/discord_logic.test.js). discord.js le usa con i dati veri.
// Regole (decisione del 03/12/2026):
// - entrare: se Discord è già collegato a un profilo Atlas → si entra in quello;
//   se l'email di Discord è già di un profilo Atlas NON collegato → NON si unisce
//   da solo (sicurezza): si chiede di entrare col metodo solito e collegare Discord;
//   altrimenti → nuovo profilo Atlas (poi si sceglie l'username come sempre);
// - collegare: vietato se Discord è già di un ALTRO profilo Atlas;
// - scollegare: vietato se Discord è l'unico metodo di accesso.

/** @returns {{action:'signin',uid:string}|{action:'create'}|{action:'error',code:string}} */
function decideSignIn({ linkedUid, emailOwnerUid }) {
  if (linkedUid) return { action: 'signin', uid: linkedUid };
  if (emailOwnerUid) return { action: 'error', code: 'email-belongs-to-other' };
  return { action: 'create' };
}

/** @returns {{action:'link'}|{action:'none'}|{action:'error',code:string}} */
function decideLink({ callerUid, linkedUid }) {
  if (!callerUid) return { action: 'error', code: 'unauthenticated' };
  if (linkedUid && linkedUid !== callerUid) return { action: 'error', code: 'already-other-profile' };
  if (linkedUid === callerUid) return { action: 'none' };
  return { action: 'link' };
}

/** [otherMethods] = metodi Firebase dell'utente (password, google.com…). */
function decideUnlink({ callerUid, otherMethods }) {
  if (!callerUid) return { action: 'error', code: 'unauthenticated' };
  if (!otherMethods || otherMethods.length === 0) return { action: 'error', code: 'last-method' };
  return { action: 'unlink' };
}

module.exports = { decideSignIn, decideLink, decideUnlink };
