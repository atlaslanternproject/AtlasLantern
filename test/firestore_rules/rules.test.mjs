// Prove delle regole Firestore di AtlasLantern sull'emulatore locale.
// Nessun dato reale: progetto finto "demo-atlas", tutto resta sul computer.
// Come si lancia: vedi README.md in questa cartella (npm test).
// Le scritture imitano UserRepository.createUsername dell'app (nome + profilo in un batch).
// Se una prova fallisce: controllare ../../firestore.rules e
// lib/features/profile/domain/username_rules.dart (devono avere gli stessi limiti).
import { initializeTestEnvironment, assertSucceeds, assertFails } from '@firebase/rules-unit-testing';
import {
  doc, getDoc, getDocs, setDoc, updateDoc, deleteDoc, writeBatch,
  collection, query, where, serverTimestamp, increment, deleteField,
} from 'firebase/firestore';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

// RULES=riserva.rules (npm run riserva): prova le regole di riserva, che accettano i campi nuovi senza
// guardarci dentro; i rifiuti sul loro contenuto (LOOSE) quindi non valgono e si saltano.
const rulesPath = process.env.RULES ?? fileURLToPath(new URL('../../firestore.rules', import.meta.url));
const LOOSE = /^(147|148[beim]|148l|150|151|157[bcd]|158[de]|159[bcd])\./;
const emulator = { host: '127.0.0.1', port: 8085 };

const results = [];
async function check(name, expectOk, fn) {
  if (process.env.RULES && !expectOk && LOOSE.test(name)) return;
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
await env.clearFirestore(); // si riparte sempre da vuoto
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

// --- F5.2 (22/12/2026): personaggi in players/{uid}/characters/{id} ---
// Le scritture imitano CharacterRepository: creazione intera, poi solo i campi cambiati
// (monete come incremento, righe per identificativo) + updatedAt dal server.
const pc = (who, owner = who, id = 'pg1') => doc(user(who), 'players', owner, 'characters', id);
const newPg = (over = {}) => ({
  schema: 1,
  base: { name: 'Lucien', strength: 10, size: 'medium', ...(over.base ?? {}) },
  play: { countCoinWeight: false, purse: {}, items: {}, ...(over.play ?? {}) },
  createdAt: serverTimestamp(), updatedAt: serverTimestamp(), ...(over.top ?? {}),
});
const row = { ref: 'OBJ058', refVersion: 1, quantity: 20 };
await check('61. F5 creo il mio personaggio', true, () => setDoc(pc('u1'), newPg()));
await check('62. F5 rileggo il mio personaggio', true, () => getDoc(pc('u1')));
await check('63. F5 elenco i miei personaggi', true,
  () => getDocs(collection(user('u1'), 'players', 'u1', 'characters')));
await check('64. F5 un altro utente legge il mio personaggio', false, () => getDoc(pc('u2', 'u1')));
await check('65. F5 un altro utente elenca i miei personaggi', false,
  () => getDocs(collection(user('u2'), 'players', 'u1', 'characters')));
await check('66. F5 un altro utente modifica il mio personaggio', false,
  () => updateDoc(pc('u2', 'u1'), { 'base.name': 'Rubato', updatedAt: serverTimestamp() }));
await check('67. F5 un altro utente crea un personaggio nel mio spazio', false,
  () => setDoc(pc('u2', 'u1', 'pg9'), newPg()));
await check('68. F5 un altro utente cancella il mio personaggio', false, () => deleteDoc(pc('u2', 'u1')));
await check('69. F5 senza accesso leggo un personaggio', false,
  () => getDoc(doc(anon, 'players', 'u1', 'characters', 'pg1')));
await check('70. F5 senza accesso scrivo un personaggio', false,
  () => setDoc(doc(anon, 'players', 'u1', 'characters', 'pg8'), newPg()));
await check('71. F5 aggiungo 20 frecce e 5 mo (solo i campi cambiati)', true,
  () => updateDoc(pc('u1'), {
    'play.items.abcdefghij': row, 'play.purse.MON004': increment(5), updatedAt: serverTimestamp() }));
await check('72. F5 monete sotto zero (due dispositivi senza rete) accettate', true,
  () => updateDoc(pc('u1'), { 'play.purse.MON004': increment(-50), updatedAt: serverTimestamp() }));
await check('73. F5 dopo le monete sotto zero i salvataggi continuano', true,
  () => updateDoc(pc('u1'), { 'base.name': 'Lucien Vael', updatedAt: serverTimestamp() }));
await check('74. F5 una freccia usata (incremento) e la riga tolta (cancellazione)', true, async () => {
  await updateDoc(pc('u1'), { 'play.items.abcdefghij.quantity': increment(-1), updatedAt: serverTimestamp() });
  return updateDoc(pc('u1'), { 'play.items.abcdefghij': deleteField(), updatedAt: serverTimestamp() });
});
await check('75. F5 avanzo di una riga tolta su un altro dispositivo accettato', true,
  () => updateDoc(pc('u1'), { 'play.items.abcdefghij.quantity': increment(-1), updatedAt: serverTimestamp() }));
await check('76. F5 nome di 41 caratteri', false, () => setDoc(pc('u1', 'u1', 'pg2'), newPg({ base: { name: 'x'.repeat(41) } })));
await check('77. F5 nome di 40 caratteri', true, () => setDoc(pc('u1', 'u1', 'pg2'), newPg({ base: { name: 'x'.repeat(40) } })));
await check('78. F5 Forza 0', false, () => updateDoc(pc('u1'), { 'base.strength': 0, updatedAt: serverTimestamp() }));
await check('79. F5 Forza 31', false, () => updateDoc(pc('u1'), { 'base.strength': 31, updatedAt: serverTimestamp() }));
await check('80. F5 Forza 30', true, () => updateDoc(pc('u1'), { 'base.strength': 30, updatedAt: serverTimestamp() }));
await check('81. F5 taglia sconosciuta', false, () => updateDoc(pc('u1'), { 'base.size': 'enorme', updatedAt: serverTimestamp() }));
await check('82. F5 campo in più in cima', false, () => setDoc(pc('u1', 'u1', 'pg3'), newPg({ top: { admin: true } })));
await check('83. F5 campo in più in "base"', false, () => updateDoc(pc('u1'), { 'base.level': 20, updatedAt: serverTimestamp() }));
await check('84. F5 moneta sconosciuta', false, () => updateDoc(pc('u1'), { 'play.purse.MON999': 1, updatedAt: serverTimestamp() }));
await check('85. F5 moneta non intera', false, () => updateDoc(pc('u1'), { 'play.purse.MON001': 1.5, updatedAt: serverTimestamp() }));
const rows = (n) => Object.fromEntries(Array.from({ length: n }, (_, i) => [`r${String(i).padStart(9, '0')}`, row]));
await check('86. F5 300 righe nell\'inventario', true, () => setDoc(pc('u1', 'u1', 'pg4'), newPg({ play: { items: rows(300) } })));
await check('87. F5 301 righe nell\'inventario', false, () => setDoc(pc('u1', 'u1', 'pg5'), newPg({ play: { items: rows(301) } })));
await check('88. F5 data scritta dal telefono invece che dal server', false,
  () => updateDoc(pc('u1'), { 'base.name': 'X', updatedAt: new Date() }));
await check('89. F5 modifica senza la data di aggiornamento', false, () => updateDoc(pc('u1'), { 'base.name': 'X' }));
await check('90. F5 cambio la data di creazione', false,
  () => updateDoc(pc('u1'), { createdAt: serverTimestamp(), updatedAt: serverTimestamp() }));
await check('91. F5 identificativo del personaggio di 41 caratteri', false,
  () => setDoc(pc('u1', 'u1', 'p'.repeat(41)), newPg()));
await check('92. F5 cancello un mio personaggio', true, () => deleteDoc(pc('u1', 'u1', 'pg4')));
// Eliminazione dell'account come AccountDeletion: personaggi, poi profilo + nome insieme.
await check('93. F5 elimino l\'account: prima i personaggi, poi profilo e nome', true, async () => {
  const db = user('u10');
  await setDoc(doc(db, 'players', 'u10', 'characters', 'a'), newPg());
  await setDoc(doc(db, 'players', 'u10', 'characters', 'b'), newPg());
  const all = await getDocs(collection(db, 'players', 'u10', 'characters'));
  const del = writeBatch(db);
  all.docs.forEach((d) => del.delete(d.ref));
  await del.commit();
  const b = writeBatch(db);
  b.delete(doc(db, 'usernames', 'abc'));
  b.delete(doc(db, 'players', 'u10'));
  return b.commit();
});
await check('94. F5 dopo l\'eliminazione non resta nessun personaggio', true, async () => {
  const left = await getDocs(collection(user('u10'), 'players', 'u10', 'characters'));
  if (left.size !== 0) throw new Error(`restano ${left.size} personaggi`);
});
// --- Schema 2 del personaggio (26/12/2026, docs/decisioni/SCHEMA-PERSONAGGIO-2.md) ---
// Le scritture imitano l'app nuova (character_codec.dart / character_changes.dart): il
// personaggio nuovo si crea in schema 2; uno schema 1 passa allo schema 2 alla prima
// modifica scrivendo "schema" e tutto "base" insieme. L'app vecchia scrive solo i campi cambiati.
const abil = (over = {}) => ({ AST001: 10, AST002: 14, AST003: 14, AST004: 14, AST005: 14, AST006: 18, ...over });
const base2 = (over = {}) => ({ name: 'Lucien', size: 'medium', abilities: abil(), ...over });
const pg2 = (over = {}) => ({
  schema: 2, base: base2(over.base ?? {}),
  play: { countCoinWeight: false, purse: {}, items: {}, ...(over.play ?? {}) },
  createdAt: serverTimestamp(), updatedAt: serverTimestamp(),
});
const lv20 = () => base2({
  abilityMethod: 'standard',
  species: { id: 'SPC009', option: 'abyssal', spellAbility: 'AST006' },
  background: { id: 'BCK001', increase: { AST005: 2, AST006: 1 } },
  languages: ['LNG001', 'LNG003', 'LNG010'],
  classes: [{
    id: 'CLS012', level: 20, subclass: 'SCL012', skills: ['ABL003', 'ABL007'],
    hp: [8, ...Array(19).fill(5)],
    choices: Object.fromEntries([['eldritchInvocations_1', Array.from({ length: 10 }, (_, i) => 'invocation' + i)],
      ...Array.from({ length: 39 }, (_, i) => ['choice' + i, Array(30).fill('agonizingBlast')])]),
  }],
  feats: [{ id: 'TLN048', source: 'background', level: 1, choices: { spellList: ['wizard'], cantrips: ['CAN005', 'CAN020'] } },
    ...[4, 8, 12, 16].map((l) => ({ id: 'TLN009', source: 'class', level: l, choices: { abilities: ['AST006', 'AST006'] } })),
    ...Array.from({ length: 25 }, () => ({ id: 'TLN001', source: 'other', level: 1 }))],
  spells: { cantrips: Array(12).fill('CAN010'), prepared: Array(40).fill('SPL001'), book: Array(100).fill('SPL002') },
  equipment: { class: 'a', background: 'b' },
  overrides: Array.from({ length: 40 }, (_, i) => ({ path: 'classes.0.hp.' + i, value: 7, base: 5 })),
});
const pg2r = (who, id) => pc(who, who, id);
await check('95. S2 creo un personaggio in schema 2', true, () => setDoc(pg2r('u1', 's2a'), pg2()));
await check('96. S2 punteggio 0 rifiutato', false, () => updateDoc(pg2r('u1', 's2a'), { 'base.abilities.AST002': 0, updatedAt: serverTimestamp() }));
await check('97. S2 punteggio 31 rifiutato', false, () => updateDoc(pg2r('u1', 's2a'), { 'base.abilities.AST002': 31, updatedAt: serverTimestamp() }));
await check('98. S2 solo 5 punteggi rifiutato', false, () => updateDoc(pg2r('u1', 's2a'), { 'base.abilities.AST006': deleteField(), updatedAt: serverTimestamp() }));
await check('99. S2 settimo campo nei punteggi rifiutato', false, () => updateDoc(pg2r('u1', 's2a'), { 'base.abilities.AST007': 10, updatedAt: serverTimestamp() }));
await check('100. S2 campo sconosciuto in "base" rifiutato', false, () => updateDoc(pg2r('u1', 's2a'), { 'base.level': 20, updatedAt: serverTimestamp() }));
await check('101. S2 livello 0 rifiutato', false, () => updateDoc(pg2r('u1', 's2a'), { 'base.classes': [{ id: 'CLS001', level: 0, hp: [] }], updatedAt: serverTimestamp() }));
await check('102. S2 livello 21 rifiutato', false, () => updateDoc(pg2r('u1', 's2a'), { 'base.classes': [{ id: 'CLS001', level: 21, hp: [12] }], updatedAt: serverTimestamp() }));
await check('103. S2 due classi accettate salendo di livello (dal 31/12/2026)', true, () => updateDoc(pg2r('u1', 's2a'), {
  'base.classes': [{ id: 'CLS001', level: 1, hp: [12] }, { id: 'CLS002', level: 1, hp: [8] }], updatedAt: serverTimestamp() }));
await check('104. S2 passaggio 1 -> 2 (schema e base insieme, piu\' le monete cambiate)', true, async () => {
  await setDoc(pg2r('u1', 'old1'), newPg({ base: { strength: 17, size: 'small' }, play: { items: { abcdefghij: row }, purse: { MON004: 25 } } }));
  return updateDoc(pg2r('u1', 'old1'), {
    schema: 2, base: { name: 'Lucien', size: 'small', abilities: abil({ AST001: 17, AST002: 10, AST003: 10, AST004: 10, AST005: 10, AST006: 10 }) },
    'play.purse.MON004': increment(5), updatedAt: serverTimestamp() });
});
await check('105. S2 ritorno 2 -> 1 rifiutato', false, () => updateDoc(pg2r('u1', 'old1'), {
  schema: 1, base: { name: 'Lucien', strength: 17, size: 'small' }, updatedAt: serverTimestamp() }));
await check('106a. S2 un altro utente non legge un mio personaggio schema 2', false, () => getDoc(pc('u2', 'u1', 's2a')));
await check('106b. S2 un altro utente non scrive un mio personaggio schema 2', false,
  () => updateDoc(pc('u2', 'u1', 's2a'), { 'base.name': 'Rubato', updatedAt: serverTimestamp() }));
await check('107. S2 la data di creazione non cambia', false, () => updateDoc(pg2r('u1', 's2a'), { createdAt: serverTimestamp(), updatedAt: serverTimestamp() }));
await check('108. S2 un personaggio schema 1 di oggi si aggiorna ancora (Forza e inventario)', true, async () => {
  await setDoc(pg2r('u1', 'old2'), newPg());
  await updateDoc(pg2r('u1', 'old2'), { 'base.strength': 15, updatedAt: serverTimestamp() });
  return updateDoc(pg2r('u1', 'old2'), { 'play.items.abcdefghij': row, updatedAt: serverTimestamp() });
});
await check('109. S2 app vecchia: cambia solo l\'inventario di un personaggio gia\' in schema 2', true,
  () => updateDoc(pg2r('u1', 'old1'), { 'play.items.abcdefghij.quantity': increment(-1), 'play.purse.MON003': increment(2), updatedAt: serverTimestamp() }));
// Modifica dell'app vecchia fatta SENZA RETE quando il personaggio era ancora schema 1 e
// arrivata DOPO il passaggio (stessa scrittura, solo in ritardo).
await check('110a. S2 app vecchia, senza rete, arriva dopo il passaggio: inventario accettato', true, async () => {
  await setDoc(pg2r('u1', 'late'), newPg({ base: { strength: 12 }, play: { items: { abcdefghij: row } } }));
  await updateDoc(pg2r('u1', 'late'), { schema: 2, base: base2({ abilities: abil({ AST001: 12 }) }), updatedAt: serverTimestamp() });
  return updateDoc(pg2r('u1', 'late'), { 'play.items.abcdefghij.quantity': increment(-3), updatedAt: serverTimestamp() });
});
await check('110b. S2 app vecchia, senza rete, arriva dopo il passaggio: Forza rifiutata (personaggio intatto)', false,
  () => updateDoc(pg2r('u1', 'late'), { 'base.strength': 14, updatedAt: serverTimestamp() }));
await check('110c. S2 dopo il rifiuto il personaggio e\' ancora schema 2 e leggibile', true, async () => {
  const d = (await getDoc(pg2r('u1', 'late'))).data();
  if (d.schema !== 2 || 'strength' in d.base || d.play.items.abcdefghij.quantity !== 17) throw new Error(JSON.stringify(d.base));
});
await check('111. S2 personaggio di 20° livello con tutte le scelte (ai massimi)', true, () => setDoc(pg2r('u1', 'lv20'), { ...pg2(), base: lv20() }));
await check('111b. S2 20° livello: modifico una scelta (solo il campo cambiato)', true,
  () => updateDoc(pg2r('u1', 'lv20'), { 'base.abilities.AST006': 20, updatedAt: serverTimestamp() }));
const big = (patch) => ({ ...pg2(), base: { ...lv20(), ...patch } });
await check('112a. S2 troppo grande: 31 talenti', false, () => setDoc(pg2r('u1', 'big1'), big({ feats: Array(31).fill({ id: 'TLN001', source: 'other', level: 1 }) })));
await check('112b. S2 troppo grande: 101 incantesimi nel libro', false, () => setDoc(pg2r('u1', 'big2'), big({ spells: { book: Array(101).fill('SPL001') } })));
await check('112c. S2 troppo grande: 41 scelte di classe', false, () => setDoc(pg2r('u1', 'big3'), big({
  classes: [{ id: 'CLS012', level: 20, hp: [8], choices: Object.fromEntries(Array.from({ length: 41 }, (_, i) => ['c' + i, ['x']])) }] })));
await check('112d. S2 troppo grande: 21 punti ferita per 20 livelli', false, () => setDoc(pg2r('u1', 'big4'), big({ classes: [{ id: 'CLS012', level: 20, hp: Array(21).fill(5) }] })));
await check('112e. S2 troppo grande: opzione della specie di 31 caratteri', false, () => setDoc(pg2r('u1', 'big5'), big({ species: { id: 'SPC009', option: 'x'.repeat(31) } })));
await check('112f. S2 troppo grande: 11 lingue', false, () => setDoc(pg2r('u1', 'big6'), big({ languages: Array(11).fill('LNG001') })));
await check('112g. S2 background con +3', false, () => setDoc(pg2r('u1', 'big7'), big({ background: { id: 'BCK001', increase: { AST001: 3, AST002: 1 } } })));
await check('112h. S2 schema 3 (app futura) rifiutato', false, () => setDoc(pg2r('u1', 'big8'), { ...pg2(), schema: 3 }));
// Limite di Firestore (massimo 1000 espressioni per richiesta): il caso peggiore, tutto al
// massimo (20° livello, 30 talenti con 10 scelte, 300 righe d'inventario, 5 monete).
const maxPg = () => ({ ...pg2({ play: { countCoinWeight: true, purse: { MON001: 1, MON002: 2, MON003: 3, MON004: 4, MON005: 5 }, items: rows(300) } }),
  base: { ...lv20(), name: 'x'.repeat(40), species: { id: 'SPC009', option: 'abyssal', spellAbility: 'AST006', skill: 'ABL013' },
    background: { id: 'BCK001', increase: { AST004: 1, AST005: 1, AST006: 1 }, tool: 'TLS003' }, languages: Array(10).fill('LNG001'),
    feats: Array(30).fill({ id: 'TLN001', source: 'other', level: 1, choices: Object.fromEntries(Array.from({ length: 10 }, (_, i) => ['k' + i, Array(10).fill('AST001')])) }) } });
await check('113. S2 limite di Firestore: creo un personaggio al massimo di tutto', true, () => setDoc(pg2r('u1', 'max'), maxPg()));
await check('113b. S2 limite di Firestore: modifico inventario e punteggi del personaggio al massimo', true,
  () => updateDoc(pg2r('u1', 'max'), { 'base.abilities.AST001': 11, 'play.items.r000000001.quantity': increment(-1), updatedAt: serverTimestamp() }));
await check('114. S2 modifica di una sola parte non valida (specie senza codice) rifiutata', false,
  () => updateDoc(pg2r('u1', 'max'), { 'base.species': { option: 'abyssal' }, updatedAt: serverTimestamp() }));
// --- Aspetto, carattere e storia (30/12/2026, docs/decisioni/PROPOSTA-STORY.md) ---
// Stessi limiti di storyLimits (lib/features/characters/domain/character_story.dart).
const limits = { age: 40, height: 40, weight: 40, eyes: 40, skin: 40, hair: 40, appearance: 2000, personality: 1000,
  ideals: 1000, bonds: 1000, flaws: 1000, backstory: 8000, allies: 1000 };
// Le regole hanno un limite solo, sulla somma dei testi; quello di ogni campo lo controlla l'app.
const total = Object.values(limits).reduce((a, b) => a + b, 0);
const fullStory = () => ({ ...Object.fromEntries(Object.entries(limits).map(([k, n]) => [k, 'è'.repeat(n)])), alignment: 'NG' });
// L'app scrive sempre tutti i 14 campi ('' = non scritto).
const emptyStory = { ...Object.fromEntries(Object.keys(limits).map((k) => [k, ''])), alignment: '' };
const withStory = (id, over) => () => setDoc(pg2r('u1', id), pg2({ base: { story: { ...emptyStory, ...over } } }));
const rawStory = (id, story) => () => setDoc(pg2r('u1', id), pg2({ base: { story } }));
const put = (id, fields) => () => updateDoc(pg2r('u1', id), { ...fields, updatedAt: serverTimestamp() });
await check('115a. ST story con tutti i campi vuoti', true, withStory('st1', {}));
await check('115b. ST story senza campi', false, rawStory('st5', {}));
await check('115c. ST manca un campo', false, () => { const { age, ...less } = emptyStory; return rawStory('st5', less)(); });
await check('115d. ST campo sconosciuto al posto di uno vero', false, () => { const { age, ...less } = emptyStory; return rawStory('st5', { ...less, secret: 'x' })(); });
await check('116. ST story completa', true, withStory('st2', { ...Object.fromEntries(Object.keys(limits).map((k) => [k, 'Testo'])), alignment: 'CE' }));
await check('117. ST tutti i testi alla lunghezza massima', true, withStory('st3', fullStory()));
await check('118. ST campo sconosciuto', false, withStory('st5', { age: '24', secret: 'x' }));
await check('119a. ST testi troppo lunghi in tutto (limite + 1)', false, withStory('st5', { ...fullStory(), age: 'x'.repeat(41) }));
await check('119b. ST un testo solo oltre il limite totale', false, withStory('st5', { backstory: 'x'.repeat(total + 1) }));
await check('119c. ST nome di campo che ne contiene uno valido', false, withStory('st5', { ages: 'x' }));
await check('119d. ST nome di campo con una virgola', false, withStory('st5', { 'age,hair': 'x' }));
for (const k of Object.keys(limits)) {
  await check(`120. ST "${k}" numero al posto del testo`, false, withStory('st5', { [k]: 5 }));
  await check(`121. ST "${k}" lista al posto del testo`, false, withStory('st5', { [k]: ['x'] }));
}
await check('122. ST allineamento sconosciuto', false, withStory('st5', { alignment: 'XX' }));
await check('123. ST story che non è una mappa', false, rawStory('st5', 'testo'));
await check('124. ST cambio un solo testo (solo il campo cambiato)', true, put('st2', { 'base.story.age': '25' }));
await check('125. ST cambio un solo testo, troppo lungo', false, put('st2', { 'base.story.age': 'x'.repeat(total + 1) }));
await check('126. ST aggiungo story a un personaggio schema 2 che non l\'aveva', true, put('s2a', { 'base.story': { ...emptyStory, hair: 'Rossi' } }));
await check('127. ST tolgo tutta la story', true, put('s2a', { 'base.story': deleteField() }));
await check('128. ST app vecchia: cambia nome e inventario, la story resta', true, async () => {
  await put('st2', { 'base.name': 'Nuovo', 'play.items.abcdefghij': row })();
  const d = (await getDoc(pg2r('u1', 'st2'))).data();
  if (d.base.story.backstory !== 'Testo') throw new Error('story persa');
});
await check('129. ST un altro utente non legge', false, () => getDoc(pc('u2', 'u1', 'st2')));
await check('130. ST un altro utente non scrive la story', false, () => updateDoc(pc('u2', 'u1', 'st2'), { 'base.story.age': '1', updatedAt: serverTimestamp() }));
await check('131. ST story su un personaggio schema 1 (senza passaggio)', false, async () => {
  await setDoc(pg2r('u1', 'st6'), newPg());
  return put('st6', { 'base.story': { ...emptyStory, age: '1' } })();
});
await check('132. ST passaggio 1 -> 2 con la story al massimo', true, () => updateDoc(pg2r('u1', 'st6'), {
  schema: 2, base: base2({ story: fullStory() }), updatedAt: serverTimestamp() }));
// Limite di 1000 espressioni con TUTTO al massimo, testi compresi: creazione, modifica di tutto,
// passaggio 1 -> 2 (il caso peggiore: controlla tutto "base" e confronta il vecchio).
const maxAll = () => { const m = maxPg(); return { ...m, base: { ...m.base, story: fullStory() } }; };
await check('133. ST limite di Firestore: creo un personaggio al massimo di tutto, testi pieni', true, () => setDoc(pg2r('u1', 'max2'), maxAll()));
await check('134. ST limite di Firestore: cambio TUTTO "base" e la borsa insieme', true, () => {
  const b = maxAll().base;
  return updateDoc(pg2r('u1', 'st1'), { base: b, 'play.purse': { MON001: 1, MON002: 2, MON003: 3, MON004: 4, MON005: 5 }, updatedAt: serverTimestamp() });
});
await check('135. ST limite di Firestore: passaggio 1 -> 2 al massimo di tutto', true, async () => {
  await setDoc(pg2r('u1', 'st7'), newPg());
  return updateDoc(pg2r('u1', 'st7'), { schema: 2, base: maxAll().base, 'play.purse': { MON001: 1, MON002: 2, MON003: 3, MON004: 4, MON005: 5 }, updatedAt: serverTimestamp() });
});
// --- Sali di livello (30/12/2026): l'app riscrive la classe e aggiunge talenti e incantesimi, in una
// scrittura sola. Una classe: le regole non cambiano. Stessi campi di level_up_result.dart.
const warlock = (level, more = {}) => [{ id: 'CLS012', level, skills: ['ABL003', 'ABL007'], hp: [8, ...Array(level - 1).fill(5)], ...more }];
await check('136. LV dal 3º al 4º livello: classe, talento e incantesimi insieme', true, async () => {
  await setDoc(pg2r('u1', 'up1'), pg2({ base: { classes: warlock(3, { subclass: 'SCL012' }), spells: { cantrips: ['CAN010', 'CAN020'], prepared: ['SPL001'] } } }));
  return put('up1', { 'base.classes': warlock(4, { subclass: 'SCL012' }), 'base.spells.cantrips': ['CAN010', 'CAN020', 'CAN005'],
    'base.spells.prepared': ['SPL001', 'SPL002'], 'base.feats': [{ id: 'TLN009', source: 'class', level: 4, choices: { abilities: ['AST006', 'AST006'] } }] })();
});
await check('137. LV annullo la salita: torna il 3º livello', true, put('up1', {
  'base.classes': warlock(3, { subclass: 'SCL012' }), 'base.spells.cantrips': ['CAN010', 'CAN020'], 'base.spells.prepared': ['SPL001'], 'base.feats': deleteField() }));
await check('138. LV 20º livello con dono epico e aumenti della classe (massimi 30 e 25)', true, put('up1', {
  'base.classes': warlock(20, { choices: { classAbilities: Array(4).fill('AST001').concat(Array(4).fill('AST003')), classAbilityMax: ['25'] } }),
  'base.feats': [{ id: 'TLN060', source: 'class', level: 19, choices: { abilities: ['AST006'], abilityMax: ['30'] } }] }));
await check('139. LV più punti ferita che livelli', false, put('up1', { 'base.classes': [{ id: 'CLS012', level: 5, hp: Array(6).fill(5) }] }));
await check('140. LV un altro utente non fa salire il mio personaggio', false,
  () => updateDoc(pc('u2', 'u1', 'up1'), { 'base.classes': warlock(5), updatedAt: serverTimestamp() }));
// --- Stato di gioco, incantesimi per classe, più classi, compagni (31/12/2026, un cambio solo:
// docs/decisioni/PROPOSTA-UNICA-STATO-E-CLASSI.md). Stessi limiti di character_limits.dart.
const state = (over = {}) => ({ damage: 0, temp: 0, slots: {}, hitDice: {}, uses: {}, inspiration: false, conditions: {}, exhaustion: 0,
  concentration: '', deathOk: 0, deathFail: 0, ...over });
const many = (n, k, v) => Object.fromEntries(Array.from({ length: n }, (_, i) => [k + i, v]));
const fullState = () => state({ damage: 999, temp: 999, slots: many(10, 's', 4), hitDice: many(4, 'CLS00', 5), uses: many(60, 'feature', 3), inspiration: true,
  conditions: many(20, 'CND', { duration: '1 minuto' }), exhaustion: 6, concentration: 'SPL0000001', deathOk: 3, deathFail: 3 });
await setDoc(pg2r('u1', 'g1'), pg2());
await check('141. SG prima volta: stato intero su un personaggio schema 2', true, put('g1', { 'play.state': state({ damage: 7, slots: { 1: 1, pact: 2 }, hitDice: { CLS012: 1 }, conditions: { CND002: {} }, concentration: 'SPL088' }) }));
await check('142. SG un campo solo: danni come differenza', true, put('g1', { 'play.state.damage': increment(5) }));
await check('143. SG due dispositivi: danni sotto zero accettati', true, put('g1', { 'play.state.damage': increment(-20) }));
await check('144. SG slot speso, usi e Dadi Vita', true, put('g1', { 'play.state.slots.1': increment(1), 'play.state.uses.rage': 2, 'play.state.hitDice.CLS007': 1 }));
await check('145. SG tutto al massimo', true, put('g1', { 'play.state': fullState() }));
await check('146. SG riposo lungo: tolgo lo stato', true, put('g1', { 'play.state': deleteField() }));
for (const [name, over] of Object.entries({ 'campo sconosciuto in più': { secret: 1 }, 'danni 1000': { damage: 1000 }, 'danni -1000': { damage: -1000 }, 'danni con la virgola': { damage: 1.5 },
  'danni testo': { damage: '5' }, 'temporanei negativi': { temp: -1 }, 'temporanei 1000': { temp: 1000 }, '11 tipi di slot': { slots: many(11, 's', 1) }, 'slot elenco': { slots: [1] },
  '5 classi di Dadi Vita': { hitDice: many(5, 'c', 1) }, '61 usi': { uses: many(61, 'u', 1) }, 'ispirazione numero': { inspiration: 1 }, '21 condizioni': { conditions: many(21, 'c', {}) },
  'condizioni testo': { conditions: 'CND001' }, 'condizioni elenco': { conditions: ['CND001'] }, 'indebolimento 7': { exhaustion: 7 }, 'indebolimento -1': { exhaustion: -1 }, 'concentrazione lunga': { concentration: 'x'.repeat(11) },
  'concentrazione numero': { concentration: 1 }, '4 successi': { deathOk: 4 }, '4 fallimenti': { deathFail: 4 }, 'fallimenti -1': { deathFail: -1 } })) {
  await check(`147. SG rifiutato: ${name}`, false, put('g1', { 'play.state': state(over) }));
}
await check('148a. SG campo che manca: accettato (vale 0)', true, () => { const { temp, ...less } = state(); return put('g1', { 'play.state': less })(); });
await check('148b. SG campo sconosciuto al posto di uno vero', false, () => { const { temp, ...less } = state(); return put('g1', { 'play.state': { ...less, tmp: 0 } })(); });
await check('148c. SG primo colpo: un campo solo, senza creare gli altri', true, async () => { await put('g1', { 'play.state': deleteField() })(); return put('g1', { 'play.state.damage': increment(3) })(); });
await check('148d. SG due dispositivi creano lo stato senza rete: si sommano', true, async () => {
  await put('g1', { 'play.state': deleteField() })();
  await put('g1', { 'play.state.damage': increment(7), 'play.state.slots.pact': increment(1), 'play.state.conditions.CND005': {} })();
  await put('g1', { 'play.state.damage': increment(5), 'play.state.slots.1': increment(1), 'play.state.conditions.CND012': {}, 'play.state.inspiration': true })();
  const s = (await getDoc(pg2r('u1', 'g1'))).data().play.state;
  if (s.damage !== 12 || s.slots.pact !== 1 || s.slots[1] !== 1 || Object.keys(s.conditions).length !== 2) throw new Error(JSON.stringify(s));
});
await check('148e. SG 11 campi di cui uno sconosciuto', false, () => { const { temp, ...less } = fullState(); return put('g1', { 'play.state': { ...less, tmp: 0 } })(); });
await check('148f. SG tolgo la borsa', false, put('g1', { 'play.purse': deleteField() }));
await check('148g. SG tolgo gli oggetti', false, put('g1', { 'play.items': deleteField() }));
await check('148h. SG tolgo tutto il gioco', false, put('g1', { play: deleteField() }));
await check('148i. SG danni con la virgola in un campo solo', false, put('g1', { 'play.state.damage': 2.5 }));
for (const [name, over] of Object.entries({ 'livello testo': { level: '5' }, 'livello con la virgola': { level: 5.5 }, 'livello 0': { level: 0, hp: [] }, 'codice numero': { id: 12 }, 'codice vuoto': { id: '' }, 'codice con la barra': { id: 'a/b' },
  'sottoclasse numero': { subclass: 3 }, 'scelte come elenco': { choices: ['a'] }, 'cinque competenze': { skills: Array(5).fill('A') } })) {
  await check(`148l. MC classe rifiutata: ${name}`, false, put('g1', { 'base.classes': [{ id: 'CLS012', level: 5, hp: Array(5).fill(5), ...over }] }));
}
await setDoc(pg2r('u1', 'g4'), newPg());
await check('148m. SG schema 1: stato nella stessa scrittura del passaggio rifiutato (l\'app ne fa due)', false, async () => {
  return put('g4', { schema: 2, base: base2(), 'play.state.damage': increment(4) })();
});
await check('148n. SG schema 1: prima il passaggio, poi lo stato', true, async () => {
  await put('g4', { schema: 2, base: base2() })();
  return put('g4', { 'play.state.damage': increment(4) })();
});
await check('149. SG campo sconosciuto in play', false, put('g1', { 'play.other': 1 }));
await check('150. SG non si creano personaggi con lo stato', false, () => setDoc(pg2r('u1', 'g2'), { ...pg2(), play: { ...pg2().play, state: state() } }));
await check('151. SG schema 1 non accetta lo stato', false, async () => { await setDoc(pg2r('u1', 'g3'), newPg()); return put('g3', { 'play.state': state() })(); });
await check('152. SG un altro utente non scrive lo stato', false, () => updateDoc(pc('u2', 'u1', 'g1'), { 'play.state': state(), updatedAt: serverTimestamp() }));
await check('153. SG un altro utente non legge lo stato', false, () => getDoc(pc('u2', 'u1', 'g1')));
await check('154. SG app vecchia: cambia borsa e nome, lo stato resta', true, async () => {
  await put('g1', { 'play.state': state({ damage: 9 }) })();
  await put('g1', { 'base.name': 'Nuovo', 'play.items.abcdefghij': row, 'play.purse.MON003': increment(1) })();
  const d = (await getDoc(pg2r('u1', 'g1'))).data();
  if (d.play.state.damage !== 9) throw new Error('stato perso');
});
await check('155. SG borsa non valida rifiutata anche con lo stato', false, put('g1', { 'play.purse.MON003': 'x' }));
await check('156. SG oggetto indossato', true, put('g1', { 'play.items.abcdefghij.worn': true }));
await check('157a. CO dieci compagni', true, put('g1', { 'play.companions': many(10, 'c', { ref: 'CRE001' }) }));
await check('157b. CO undici compagni', false, put('g1', { 'play.companions': many(11, 'c', { ref: 'CRE001' }) }));
await check('157c. CO compagni come elenco', false, put('g1', { 'play.companions': ['CRE001'] }));
await check('157d. CO compagni alla creazione', false, () => setDoc(pg2r('u1', 'g2'), { ...pg2(), play: { ...pg2().play, companions: {} } }));
const cls = (n, level = 5) => Array.from({ length: n }, (_, i) => ({ id: 'CLS00' + (i + 1), level, hp: Array(level).fill(5) }));
await check('158a. MC seconda classe salendo di livello', true, put('g1', { 'base.classes': cls(2) }));
await check('158b. MC quattro classi', true, put('g1', { 'base.classes': cls(4) }));
await check('158c. MC cinque classi', false, put('g1', { 'base.classes': cls(5) }));
for (const i of [1, 2, 3]) await check(`158d. MC classe ${i + 1} non valida`, false, put('g1', { 'base.classes': cls(4).map((c, k) => (k === i ? { ...c, level: 21 } : c)) }));
await check('158e. MC non si creano personaggi con due classi', false, () => setDoc(pg2r('u1', 'g2'), pg2({ base: { classes: cls(2) } })));
await check('159a. MC incantesimi della seconda classe e doni', true, put('g1', { 'base.spells': { prepared: ['SPL001'], more: { CLS007: { cantrips: ['CAN001'], prepared: ['SPL002'], book: ['SPL002'] } }, extra: ['SPL003'] } }));
await check('159b. MC quattro elenchi in più', false, put('g1', { 'base.spells': { more: many(4, 'CLS00', {}) } }));
await check('159c. MC 41 doni', false, put('g1', { 'base.spells': { extra: Array(41).fill('SPL001') } }));
await check('159d. MC doni come testo', false, put('g1', { 'base.spells': { extra: 'SPL001' } }));
await check('159e. MC app vecchia: cambia i preparati, il resto resta', true, async () => {
  await put('g1', { 'base.spells.prepared': ['SPL005'] })();
  const d = (await getDoc(pg2r('u1', 'g1'))).data();
  if (!d.base.spells.more.CLS007 || d.base.classes.length !== 4) throw new Error('perso');
});
// Limite di 1000 espressioni: tutto "base" (4 classi), borsa, stato e compagni nella stessa scrittura.
const maxMulti = () => { const b = maxAll().base; const c = b.classes[0]; return { ...b, classes: [5, 5, 5, 5].map((level) => ({ ...c, level, hp: Array(level).fill(5) })),
  spells: { ...b.spells, more: many(3, 'CLS00', { prepared: Array(25).fill('SPL001') }), extra: Array(40).fill('SPL001') } }; };
await check('160. SG limite di Firestore: 300 oggetti, monete e stato insieme', true, () => updateDoc(pg2r('u1', 'max'), {
  'play.items': rows(300), 'play.purse': { MON001: 2, MON002: 2, MON003: 3, MON004: 4, MON005: 5 }, 'play.state': fullState(), updatedAt: serverTimestamp() }));
await check('161. MC limite di Firestore: salita con quattro classi, incantesimi, talenti, punteggi e stato', true, () => { const b = maxMulti(); return updateDoc(pg2r('u1', 's2a'), {
  'base.classes': b.classes, 'base.spells': b.spells, 'base.feats': b.feats, 'base.abilities': b.abilities, 'play.state': fullState(), updatedAt: serverTimestamp() }); });
// Cambiare in UNA scrittura ogni parte del personaggio, con quattro classi, supera il limite: l'app non
// lo fa mai (scrive solo i campi cambiati). Se un giorno servisse, va diviso in due scritture.
await env.cleanup();

// --- Risultato ---
for (const [state, name] of results) console.log(state, name);
const failed = results.filter(([state]) => state === 'KO!').length;
console.log(`\n${results.length - failed}/${results.length} come atteso`);
process.exit(failed ? 1 : 0);
