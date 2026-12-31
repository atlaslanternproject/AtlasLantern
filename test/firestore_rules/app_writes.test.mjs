// Le scritture VERE dell'app (build/app_writes.json, create da test/characters/state/app_writes_test.dart)
// mandate all'emulatore una dopo l'altra, come farebbe character_repository.dart (31/12/2026).
// Alla fine il documento sul server deve essere identico a quello che l'app si aspetta.
// RULES=<file>: altre regole. SOLO_APERTURA=1: con le regole online di oggi, dove lo stato di gioco è
// spento: i personaggi si creano, si rileggono e si salvano, e lo stato è rifiutato.
import { initializeTestEnvironment, assertFails } from '@firebase/rules-unit-testing';
import { doc, getDoc, setDoc, updateDoc, serverTimestamp, increment, deleteField } from 'firebase/firestore';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { isDeepStrictEqual } from 'node:util';

const here = (p) => fileURLToPath(new URL(p, import.meta.url));
const all = JSON.parse(readFileSync(here('../../build/app_writes.json'), 'utf8'));
const env = await initializeTestEnvironment({
  projectId: 'demo-atlas',
  firestore: { host: '127.0.0.1', port: 8085, rules: readFileSync(process.env.RULES ?? here('../../firestore.rules'), 'utf8') },
});
await env.clearFirestore();
const db = env.authenticatedContext('u1', { email: 'u1@test.it' }).firestore();
const value = (v) => (v?.$inc !== undefined ? increment(v.$inc) : v?.$del ? deleteField() : v);
const plain = ({ createdAt, updatedAt, ...rest }) => rest;
const bad = [];
let writes = 0;

for (const c of all) {
  const ref = doc(db, 'players', 'u1', 'characters', c.id), now = () => serverTimestamp();
  await setDoc(ref, { ...c.start, createdAt: now(), updatedAt: now() }).catch((e) => bad.push(`${c.id} creazione: ${e.message.slice(0, 160)}`));
  if (process.env.SOLO_APERTURA) {
    if (!isDeepStrictEqual(plain((await getDoc(ref)).data()), c.start)) bad.push(`${c.id}: riletto diverso`);
    await updateDoc(ref, { 'base.name': 'Nuovo nome', 'play.purse.MON004': increment(5), updatedAt: now() }).catch((e) => bad.push(`${c.id} modifica: ${e.message.slice(0, 160)}`));
    await assertFails(updateDoc(ref, { 'play.state.damage': increment(3), updatedAt: now() })).catch(() => bad.push(`${c.id}: stato accettato`));
    writes += 2;
    continue;
  }
  for (const s of c.steps) {
    writes++;
    await updateDoc(ref, { ...Object.fromEntries(Object.entries(s.fields).map(([k, v]) => [k, value(v)])), updatedAt: now() })
      .catch((e) => bad.push(`${c.id} ${s.step}: ${e.message.slice(0, 160)}`));
  }
  const end = plain((await getDoc(ref)).data());
  if (!isDeepStrictEqual(end, c.end)) bad.push(`${c.id}: documento diverso\n  server ${JSON.stringify(end.play)}\n  app    ${JSON.stringify(c.end.play)}`);
}
console.log(`${all.length} personaggi, ${writes} scritture, problemi: ${bad.length}`);
bad.slice(0, 12).forEach((b) => console.log(b));
await env.cleanup();
process.exit(bad.length ? 1 : 0);
