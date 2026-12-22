// Prove delle regole di Cloud Storage (ritratto del profilo) sull'emulatore locale.
// Progetto finto "demo-atlas": nessun file reale, nessun costo. Lanciato da npm test.
// Se una prova fallisce: controllare ../../storage.rules.
import { initializeTestEnvironment, assertSucceeds, assertFails } from '@firebase/rules-unit-testing';
import { ref, uploadBytes, getBytes, deleteObject } from 'firebase/storage';
import { doc, setDoc } from 'firebase/firestore';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

const rulesPath = fileURLToPath(new URL('../../storage.rules', import.meta.url));
const fsRulesPath = fileURLToPath(new URL('../../firestore.rules', import.meta.url));
const results = [];
async function check(name, expectOk, fn) {
  try {
    await (expectOk ? assertSucceeds(fn()) : assertFails(fn()));
    results.push(['OK ', name]);
  } catch (e) {
    results.push(['KO!', `${name}  -> ${String(e.message ?? e).split('\n')[0]}`]);
  }
}

const env = await initializeTestEnvironment({
  projectId: 'demo-atlas',
  storage: { host: '127.0.0.1', port: 9199, rules: readFileSync(rulesPath, 'utf8') },
  // Firestore serve alle regole del pacchetto privato (lista del gruppo).
  firestore: { host: '127.0.0.1', port: 8085, rules: readFileSync(fsRulesPath, 'utf8') },
});
const st = (uid) => env.authenticatedContext(uid).storage();
const anon = env.unauthenticatedContext().storage();
const avatar = (s, uid) => ref(s, `users/${uid}/profile/avatar`);
const small = new Uint8Array(50 * 1024); // 50 KB
const big = new Uint8Array(1024 * 1024 + 10); // poco più di 1 MB

await check('S1. carico il mio ritratto (JPEG, 50 KB)', true,
  () => uploadBytes(avatar(st('u1'), 'u1'), small, { contentType: 'image/jpeg' }));
await check('S2. lo sostituisco (PNG)', true,
  () => uploadBytes(avatar(st('u1'), 'u1'), small, { contentType: 'image/png' }));
await check('S3. file oltre 1 MB', false,
  () => uploadBytes(avatar(st('u1'), 'u1'), big, { contentType: 'image/jpeg' }));
await check('S4. file che non è un\'immagine', false,
  () => uploadBytes(avatar(st('u1'), 'u1'), small, { contentType: 'application/pdf' }));
await check('S5. carico il ritratto di un altro', false,
  () => uploadBytes(avatar(st('u2'), 'u1'), small, { contentType: 'image/jpeg' }));
await check('S6. senza accesso non carico nulla', false,
  () => uploadBytes(avatar(anon, 'u1'), small, { contentType: 'image/jpeg' }));
await check('S7. con accesso vedo il ritratto di un altro', true,
  () => getBytes(avatar(st('u2'), 'u1')));
await check('S8. senza accesso non lo vedo', false,
  () => getBytes(avatar(anon, 'u1')));
await check('S9. file in un altro percorso', false,
  () => uploadBytes(ref(st('u1'), 'users/u1/altro.jpg'), small, { contentType: 'image/jpeg' }));
await check('S10. cancello il ritratto di un altro', false,
  () => deleteObject(avatar(st('u2'), 'u1')));
await check('S11. cancello il mio ritratto', true,
  () => deleteObject(avatar(st('u1'), 'u1')));
// --- Pacchetto privato del compendio (08/12/2026): solo la lista del gruppo ---
const priv = (s) => ref(s, 'compendium/privato/spells_privato.json');
await env.withSecurityRulesDisabled(async (ctx) => {
  await setDoc(doc(ctx.firestore(), 'groupMembers', 'g1'), { username: 'amico', addedAt: 1 });
  await uploadBytes(priv(ctx.storage()), new TextEncoder().encode('{}'), { contentType: 'application/json' });
});
await check('S12. chi è nella lista del gruppo scarica il pacchetto privato', true,
  () => getBytes(priv(st('g1'))));
await check('S13. chi NON è nella lista non lo scarica', false,
  () => getBytes(priv(st('u2'))));
await check('S14. senza accesso non lo scarica', false,
  () => getBytes(priv(anon)));
await check('S15. nemmeno chi è nella lista può caricarlo o cambiarlo', false,
  () => uploadBytes(priv(st('g1')), new TextEncoder().encode('{}'), { contentType: 'application/json' }));
await check("S16. nessuno lo cancella dall'app", false,
  () => deleteObject(priv(st('g1'))));
await check('S17. altri file in compendium/ restano chiusi', false,
  () => getBytes(ref(st('g1'), 'compendium/altro.json')));
await env.cleanup();

for (const [state, name] of results) console.log(state, name);
const failed = results.filter(([state]) => state === 'KO!').length;
console.log(`\nStorage: ${results.length - failed}/${results.length} come atteso`);
process.exit(failed ? 1 : 0);
