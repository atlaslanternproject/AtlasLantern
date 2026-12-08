// Prove delle regole Firestore di AtlasLantern sull'emulatore locale.
// Nessun dato reale: progetto finto "demo-atlas", tutto resta sul computer.
// Come si lancia: vedi README.md in questa cartella (npm test).
// Le scritture imitano UserRepository.createUsername dell'app (nome + profilo in un batch).
// Se una prova fallisce: controllare ../../firestore.rules e
// lib/features/profile/domain/username_rules.dart (devono avere gli stessi limiti).
import { initializeTestEnvironment, assertSucceeds, assertFails } from '@firebase/rules-unit-testing';
import {
  doc, getDoc, getDocs, setDoc, updateDoc, deleteDoc, writeBatch,
  collection, query, where, serverTimestamp,
} from 'firebase/firestore';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

const rulesPath = fileURLToPath(new URL('../../firestore.rules', import.meta.url));
const emulator = { host: '127.0.0.1', port: 8085 };

const results = [];
async function check(name, expectOk, fn) {
  try {
    await (expectOk ? assertSucceeds(fn()) : assertFails(fn()));
    results.push(['OK ', name]);
  } catch (e) {
    results.push(['KO!', `${name}  -> ${String(e.message ?? e).split('\n')[0]}`]);
  }
}

// Stessa scrittura che fa l'app. "over" serve a falsare un pezzo alla volta.
function appBatch(db, uid, username, email, over = {}) {
  const lower = over.docId ?? username.toLowerCase();
  const batch = writeBatch(db);
  batch.set(doc(db, 'usernames', lower),
    over.nameData ?? { uid, createdAt: serverTimestamp() });
  batch.set(doc(db, 'players', uid), over.playerData ?? {
    username, usernameLower: over.usernameLower ?? lower, email, createdAt: serverTimestamp(),
  });
  return batch.commit();
}

const env = await initializeTestEnvironment({
  projectId: 'demo-atlas',
  firestore: { ...emulator, rules: readFileSync(rulesPath, 'utf8') },
});
const user = (uid) => env.authenticatedContext(uid, { email: `${uid}@test.it` }).firestore();
const anon = env.unauthenticatedContext().firestore();

// --- Creazione username ---
await check('1. utente nuovo crea "Mario_99" (nome + profilo insieme)', true,
  () => appBatch(user('u1'), 'u1', 'Mario_99', 'u1@test.it'));
await check('2. stesso utente prova un secondo nome', false,
  () => appBatch(user('u1'), 'u1', 'Luigi', 'u1@test.it'));
await check('3. altro utente prende "mario_99" gia\' preso', false,
  () => appBatch(user('u2'), 'u2', 'mario_99', 'u2@test.it'));
await check('4. altro utente prende "MARIO_99" (maiuscole = minuscole)', false,
  () => appBatch(user('u2'), 'u2', 'MARIO_99', 'u2@test.it'));
for (const bad of ['ab', 'a'.repeat(21), 'mario rossi', 'niccolò', 'mario-99', 'ma.rio']) {
  await check(`5. formato non valido "${bad}"`, false,
    () => appBatch(user('u3'), 'u3', bad, 'u3@test.it'));
}
await check('6. minimo 3 caratteri "abc" valido', true,
  () => appBatch(user('u4'), 'u4', 'abc', 'u4@test.it'));
await check('7. massimo 20 caratteri valido', true,
  () => appBatch(user('u5'), 'u5', 'A'.repeat(20), 'u5@test.it'));
await check('8. usernameLower diverso dal nome', false,
  () => appBatch(user('u6'), 'u6', 'Luigi', 'u6@test.it', { docId: 'luigi2', usernameLower: 'luigi2' }));
await check('9. email diversa da quella dell\'account', false,
  () => appBatch(user('u6'), 'u6', 'Luigi', 'altro@test.it'));
await check('10. data scritta dal telefono invece che dal server', false,
  () => appBatch(user('u6'), 'u6', 'Luigi', 'u6@test.it', {
    playerData: { username: 'Luigi', usernameLower: 'luigi', email: 'u6@test.it', createdAt: new Date() } }));
await check('11. campo in piu\' nel profilo', false,
  () => appBatch(user('u6'), 'u6', 'Luigi', 'u6@test.it', {
    playerData: { username: 'Luigi', usernameLower: 'luigi', email: 'u6@test.it', createdAt: serverTimestamp(), admin: true } }));
await check('12. nome prenotato a nome di un altro uid', false,
  () => appBatch(user('u6'), 'u6', 'Luigi', 'u6@test.it', { nameData: { uid: 'u1', createdAt: serverTimestamp() } }));
await check('13. solo il nome, senza profilo', false,
  () => setDoc(doc(user('u7'), 'usernames', 'peach'), { uid: 'u7', createdAt: serverTimestamp() }));
await check('14. solo il profilo, senza nome', false,
  () => setDoc(doc(user('u7'), 'players', 'u7'), { username: 'Peach', usernameLower: 'peach', email: 'u7@test.it', createdAt: serverTimestamp() }));
await check('15. senza accesso non si crea nulla', false,
  () => appBatch(anon, 'u8', 'Toad', 'u8@test.it'));
await check('16. dopo i rifiuti, "Luigi" e\' ancora libero per u6', true,
  () => appBatch(user('u6'), 'u6', 'Luigi', 'u6@test.it'));

// --- Letture ---
await check('17. leggo il mio profilo', true, () => getDoc(doc(user('u1'), 'players', 'u1')));
await check('18. leggo il profilo di un altro (email)', false, () => getDoc(doc(user('u2'), 'players', 'u1')));
await check('19. senza accesso leggo un profilo', false, () => getDoc(doc(anon, 'players', 'u1')));
await check('20. ricerca email per username senza accesso (vecchio login)', false,
  () => getDocs(query(collection(anon, 'players'), where('usernameLower', '==', 'mario_99'))));
await check('21. ricerca email per username con accesso (vecchio login)', false,
  () => getDocs(query(collection(user('u2'), 'players'), where('usernameLower', '==', 'mario_99'))));
await check('22. con accesso controllo se un nome e\' libero', true,
  () => getDoc(doc(user('u2'), 'usernames', 'mario_99')));
await check('23. senza accesso controllo un nome', false,
  () => getDoc(doc(anon, 'usernames', 'mario_99')));

// --- Modifiche e cancellazioni ---
await check('24. modifico il mio profilo', false,
  () => updateDoc(doc(user('u1'), 'players', 'u1'), { username: 'Altro' }));
await check('25. cancello il mio nome', false,
  () => deleteDoc(doc(user('u1'), 'usernames', 'mario_99')));
await check('26. scrivo in un\'altra collezione', false,
  () => setDoc(doc(user('u1'), 'campagne', 'x'), { a: 1 }));

// --- S13: cambio username (come UserRepository.changeUsername) ---
function renameBatch(db, uid, oldLower, newName, over = {}) {
  const newLower = newName.toLowerCase();
  const b = writeBatch(db);
  if (newLower !== oldLower) {
    b.set(doc(db, 'usernames', newLower), { uid: over.nameUid ?? uid, createdAt: serverTimestamp() });
    if (!over.keepOld) b.delete(doc(db, 'usernames', oldLower));
  }
  b.update(doc(db, 'players', uid), over.playerUpdate ?? { username: newName, usernameLower: newLower });
  return b.commit();
}
await check('27. S13 cambio "abc" → "Gandalf" (nuovo prenotato, vecchio liberato)', true,
  () => renameBatch(user('u4'), 'u4', 'abc', 'Gandalf'));
await check('28. S13 il vecchio nome "abc" ora è libero per un altro', true,
  () => appBatch(user('u9'), 'u9', 'abc', 'u9@test.it'));
await check('29. S13 cambio verso un nome già preso ("luigi")', false,
  () => renameBatch(user('u4'), 'u4', 'gandalf', 'Luigi'));
await check('30. S13 cambio senza liberare il vecchio nome (due nomi)', false,
  () => renameBatch(user('u4'), 'u4', 'gandalf', 'Frodo', { keepOld: true }));
await check('31. S13 cambio verso un nome non valido', false,
  () => renameBatch(user('u4'), 'u4', 'gandalf', 'mi'));
await check('32. S13 solo maiuscole/minuscole ("Gandalf" → "GANDALF")', true,
  () => renameBatch(user('u4'), 'u4', 'gandalf', 'GANDALF'));
await check('33. S13 cambiare anche l\'email del profilo', false,
  () => updateDoc(doc(user('u4'), 'players', 'u4'), { email: 'altra@test.it' }));
await check('34. S13 nuovo nome intestato a un altro uid', false,
  () => renameBatch(user('u4'), 'u4', 'gandalf', 'Aragorn', { nameUid: 'u1' }));
await check('35. S13 liberare il proprio nome tenendo il profilo', false,
  () => deleteDoc(doc(user('u4'), 'usernames', 'gandalf')));
await check('36. S13 cancellare il nome di un altro', false,
  () => deleteDoc(doc(user('u4'), 'usernames', 'luigi')));

// --- S13: eliminazione dell'account (profilo + nome insieme) ---
await check('37. S13 cancello solo il profilo (il nome resterebbe orfano)', false,
  () => deleteDoc(doc(user('u9'), 'players', 'u9')));
await check('38. S13 cancello il profilo di un altro', false, () => {
  const db = user('u9');
  const b = writeBatch(db);
  b.delete(doc(db, 'usernames', 'luigi'));
  b.delete(doc(db, 'players', 'u6'));
  return b.commit();
});
await check('39. S13 elimino il mio account: profilo + nome insieme', true, () => {
  const db = user('u9');
  const b = writeBatch(db);
  b.delete(doc(db, 'usernames', 'abc'));
  b.delete(doc(db, 'players', 'u9'));
  return b.commit();
});
await check('40. S13 dopo l\'eliminazione il nome "abc" è di nuovo libero', true,
  () => appBatch(user('u10'), 'u10', 'abc', 'u10@test.it'));
// --- V2 (03/12/2026): biografia, email allineata, impostazioni sull'account ---
const u10 = () => doc(user('u10'), 'players', 'u10');
await check('41. V2 scrivo la mia bio (150 caratteri)', true,
  () => updateDoc(u10(), { bio: 'x'.repeat(150) }));
await check('42. V2 bio troppo lunga (151)', false,
  () => updateDoc(u10(), { bio: 'x'.repeat(151) }));
await check('43. V2 bio che non è testo', false, () => updateDoc(u10(), { bio: 5 }));
await check('44. V2 bio + username insieme (fuori dalle regole)', false,
  () => updateDoc(u10(), { bio: 'ciao', username: 'Altro' }));
await check('45. V2 bio di un altro', false,
  () => updateDoc(doc(user('u1'), 'players', 'u10'), { bio: 'ciao' }));
await check('46. V2 email allineata a quella vera dell\'accesso', true,
  () => updateDoc(u10(), { email: 'u10@test.it' }));
await check('47. V2 email diversa da quella dell\'accesso', false,
  () => updateDoc(u10(), { email: 'finta@test.it' }));
const prefs = (who, owner = who) => doc(user(who), 'players', owner, 'settings', 'preferences');
await check('48. V2 salvo le mie impostazioni', true,
  () => setDoc(prefs('u10'), { textScale: 110, theme: 'dark' }));
await check('49. V2 rileggo le mie impostazioni', true, () => getDoc(prefs('u10')));
await check('50. V2 leggo le impostazioni di un altro', false, () => getDoc(prefs('u1', 'u10')));
await check('51. V2 scrivo le impostazioni di un altro', false,
  () => setDoc(prefs('u1', 'u10'), { theme: 'light' }));
await check('52. V2 documento con un altro nome', false,
  () => setDoc(doc(user('u10'), 'players', 'u10', 'settings', 'altro'), { a: 1 }));
const tooMany = Object.fromEntries(Array.from({ length: 41 }, (_, i) => [`k${i}`, i]));
await check('53. V2 troppe voci (41)', false, () => setDoc(prefs('u10'), tooMany));
await check('54. V2 cancello le mie impostazioni (eliminazione account)', true,
  () => deleteDoc(prefs('u10')));
// --- Lista del gruppo (08/12/2026): solo il server scrive, ognuno legge il proprio ---
await env.withSecurityRulesDisabled((ctx) =>
  setDoc(doc(ctx.firestore(), 'groupMembers', 'u10'), { username: 'abc', addedAt: 1 }));
await check('55. G leggo il MIO documento della lista del gruppo', true,
  () => getDoc(doc(user('u10'), 'groupMembers', 'u10')));
await check('56. G leggo quello di un altro', false,
  () => getDoc(doc(user('u1'), 'groupMembers', 'u10')));
await check('57. G elenco tutta la lista', false,
  () => getDocs(collection(user('u10'), 'groupMembers')));
await check('58. G mi aggiungo da solo alla lista', false,
  () => setDoc(doc(user('u1'), 'groupMembers', 'u1'), { username: 'x' }));
await check('59. G mi tolgo / cambio il mio documento', false,
  () => deleteDoc(doc(user('u10'), 'groupMembers', 'u10')));
await check('60. G senza accesso non leggo nulla', false,
  () => getDoc(doc(anon, 'groupMembers', 'u10')));
await env.cleanup();

// --- Risultato ---
for (const [state, name] of results) console.log(state, name);
const failed = results.filter(([state]) => state === 'KO!').length;
console.log(`\n${results.length - failed}/${results.length} come atteso`);
process.exit(failed ? 1 : 0);
